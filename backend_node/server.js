require('dotenv').config();
const express = require('express');
const http = require('http');
const crypto = require('crypto');
const cors = require('cors');
const { Server } = require('socket.io');
const Razorpay = require('razorpay');

const app = express();
app.use(cors());
app.use(express.json());

const server = http.createServer(app);
const io = new Server(server, {
  cors: { origin: '*', methods: ['GET', 'POST'] },
  transports: ['websocket', 'polling'],
});

// Optional Razorpay instance (initialized only when keys are present)
let razorpay = null;
if (process.env.RAZORPAY_KEY_ID && process.env.RAZORPAY_KEY_SECRET) {
  razorpay = new Razorpay({
    key_id: process.env.RAZORPAY_KEY_ID,
    key_secret: process.env.RAZORPAY_KEY_SECRET,
  });
}

// In-memory state for ₹0 starter launch (replace with PostgreSQL + Upstash Redis in production)
const activeChatSessions = new Map(); // sessionId -> { timer, remainingSeconds, balance, ratePerMin, isFreeTrial }
const liveRooms = new Map();          // roomId -> { viewers: Set<socketId> }
const kundliCache = new Map();        // cacheKey -> responseJson

// ============================================================================
// REST API ENDPOINTS
// ============================================================================

app.get('/health', (_req, res) => {
  res.json({
    status: 'ok',
    service: 'AstroVani Metered Engine',
    activeChats: activeChatSessions.size,
    activeLiveRooms: liveRooms.size,
  });
});

// 1. Create Razorpay Order for Wallet Top-Up
app.post('/api/wallet/create-order', async (req, res) => {
  try {
    const { amountInr, userId } = req.body;
    if (!amountInr || amountInr < 10) {
      return res.status(400).json({ error: 'Minimum recharge is ₹10' });
    }
    if (!razorpay) {
      return res.json({
        demoMode: true,
        orderId: `demo_order_${Date.now()}`,
        amountPaise: Math.round(amountInr * 100),
      });
    }
    const order = await razorpay.orders.create({
      amount: Math.round(amountInr * 100),
      currency: 'INR',
      receipt: `wallet_${userId}_${Date.now()}`,
    });
    res.json({ orderId: order.id, amountPaise: order.amount, currency: order.currency });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 2. Verify Razorpay Payment Signature (Critical before crediting wallet!)
app.post('/api/wallet/verify-payment', (req, res) => {
  const { razorpay_order_id, razorpay_payment_id, razorpay_signature } = req.body;
  if (!process.env.RAZORPAY_KEY_SECRET) {
    return res.json({ verified: true, demoMode: true });
  }
  const body = `${razorpay_order_id}|${razorpay_payment_id}`;
  const expected = crypto
    .createHmac('sha256', process.env.RAZORPAY_KEY_SECRET)
    .update(body)
    .digest('hex');

  if (expected === razorpay_signature) {
    // TODO: Execute atomic PostgreSQL transaction to credit `wallets` & insert into `wallet_transactions`
    return res.json({ verified: true });
  }
  return res.status(400).json({ verified: false, error: 'Invalid payment signature' });
});

// 3. Cached Free Kundli Proxy (prevents duplicate API calls)
app.post('/api/astrology/kundli', async (req, res) => {
  const { birthDate, birthTime, latitude, longitude } = req.body;
  const cacheKey = `${birthDate}_${birthTime}_${Number(latitude).toFixed(2)}_${Number(longitude).toFixed(2)}`;

  if (kundliCache.has(cacheKey)) {
    return res.json({ cached: true, data: kundliCache.get(cacheKey) });
  }

  // Plug in Prokerala OAuth token + API fetch here when PROKERALA_CLIENT_ID is configured.
  const computed = {
    ascendant: 'Leo (Simha)',
    moonSign: 'Taurus (Vrishabha)',
    nakshatra: 'Rohini (Pada 2)',
    mangalDosha: 'Low / Anshik',
    currentDasha: 'Jupiter Mahadasha -> Saturn Antardasha',
    generatedAt: new Date().toISOString(),
  };

  kundliCache.set(cacheKey, computed);
  res.json({ cached: false, data: computed });
});

// ============================================================================
// SOCKET.IO REAL-TIME ENGINE (1-on-1 Metered Chat + One-to-Many Live Chat)
// ============================================================================

io.on('connection', (socket) => {
  console.log(`[Socket Connected] ${socket.id}`);

  // --- A. 1-on-1 METERED CHAT ---
  socket.on('join_chat', ({ sessionId, userId, astrologerId, ratePerMin, walletBalance, isFreeTrial }) => {
    socket.join(`chat:${sessionId}`);

    if (!activeChatSessions.has(sessionId)) {
      const freeSeconds = 180; // 3 minutes free trial
      const paidMinutes = ratePerMin > 0 ? Math.floor(walletBalance / ratePerMin) : 0;
      const totalSeconds = isFreeTrial ? freeSeconds : paidMinutes * 60;

      const sessionState = {
        sessionId,
        userId,
        astrologerId,
        ratePerMin,
        balance: walletBalance,
        isFreeTrial: Boolean(isFreeTrial),
        remainingSeconds: totalSeconds,
        elapsedSeconds: 0,
      };

      // Authoritative Server-Side Per-Second Countdown + Per-Minute Deduction
      sessionState.timer = setInterval(() => {
        sessionState.elapsedSeconds += 1;
        sessionState.remainingSeconds = Math.max(0, sessionState.remainingSeconds - 1);

        // Deduct wallet every completed minute if paid session
        if (!sessionState.isFreeTrial && sessionState.elapsedSeconds % 60 === 0) {
          sessionState.balance = Math.max(0, Number((sessionState.balance - sessionState.ratePerMin).toFixed(2)));
          // TODO: Commit deduction to PostgreSQL `wallets` & `wallet_transactions`
        }

        io.to(`chat:${sessionId}`).emit('timer_tick', {
          sessionId,
          remainingSeconds: sessionState.remainingSeconds,
          elapsedSeconds: sessionState.elapsedSeconds,
          walletBalance: sessionState.balance,
        });

        if (sessionState.remainingSeconds <= 0) {
          clearInterval(sessionState.timer);
          activeChatSessions.delete(sessionId);
          io.to(`chat:${sessionId}`).emit('session_ended', {
            sessionId,
            reason: sessionState.isFreeTrial
              ? 'Free 3-minute trial completed. Recharge wallet to continue.'
              : 'Wallet balance exhausted.',
          });
        }
      }, 1000);

      activeChatSessions.set(sessionId, sessionState);
    }

    const current = activeChatSessions.get(sessionId);
    socket.emit('chat_joined', {
      sessionId,
      remainingSeconds: current.remainingSeconds,
      walletBalance: current.balance,
    });
  });

  socket.on('send_chat_message', ({ sessionId, senderRole, senderName, text }) => {
    const payload = {
      id: `${Date.now()}_${Math.random().toString(36).slice(2, 7)}`,
      sessionId,
      senderRole,
      senderName,
      text,
      timestamp: new Date().toISOString(),
    };
    io.to(`chat:${sessionId}`).emit('receive_chat_message', payload);
  });

  socket.on('end_chat', ({ sessionId }) => {
    const s = activeChatSessions.get(sessionId);
    if (s) {
      clearInterval(s.timer);
      activeChatSessions.delete(sessionId);
    }
    io.to(`chat:${sessionId}`).emit('session_ended', {
      sessionId,
      reason: 'Chat ended by participant.',
    });
  });

  // --- B. ONE-TO-MANY LIVE STREAM CHAT & VIRTUAL GIFTS ---
  socket.on('join_live_room', ({ roomId, viewerName }) => {
    socket.join(`live:${roomId}`);
    if (!liveRooms.has(roomId)) {
      liveRooms.set(roomId, { viewers: new Set() });
    }
    liveRooms.get(roomId).viewers.add(socket.id);

    io.to(`live:${roomId}`).emit('live_viewer_count', {
      roomId,
      count: liveRooms.get(roomId).viewers.size,
    });
    io.to(`live:${roomId}`).emit('live_comment', {
      id: `${Date.now()}`,
      senderName: 'System',
      text: `${viewerName || 'A viewer'} joined the live session`,
      isSystem: true,
    });
  });

  socket.on('send_live_comment', ({ roomId, senderName, text }) => {
    io.to(`live:${roomId}`).emit('live_comment', {
      id: `${Date.now()}_${Math.random().toString(36).slice(2, 6)}`,
      senderName,
      text,
      isSystem: false,
    });
  });

  socket.on('send_live_gift', ({ roomId, senderName, giftName, giftEmoji, priceInr }) => {
    // TODO: Verify and deduct `priceInr` atomically from PostgreSQL wallet
    io.to(`live:${roomId}`).emit('live_gift_received', {
      id: `${Date.now()}`,
      senderName,
      giftName,
      giftEmoji,
      priceInr,
    });
  });

  socket.on('leave_live_room', ({ roomId }) => {
    socket.leave(`live:${roomId}`);
    const room = liveRooms.get(roomId);
    if (room) {
      room.viewers.delete(socket.id);
      io.to(`live:${roomId}`).emit('live_viewer_count', {
        roomId,
        count: room.viewers.size,
      });
    }
  });

  socket.on('disconnect', () => {
    for (const [roomId, room] of liveRooms.entries()) {
      if (room.viewers.delete(socket.id)) {
        io.to(`live:${roomId}`).emit('live_viewer_count', {
          roomId,
          count: room.viewers.size,
        });
      }
    }
  });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`AstroVani Server running on http://localhost:${PORT}`);
});
