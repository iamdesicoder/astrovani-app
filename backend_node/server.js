require('dotenv').config();
const express = require('express');
const http = require('http');
const crypto = require('crypto');
const cors = require('cors');
const { Server } = require('socket.io');
const Razorpay = require('razorpay');

const app = express();
app.use(cors());
app.use(express.json({ limit: '10mb' }));

const server = http.createServer(app);
const io = new Server(server, {
  cors: { origin: '*', methods: ['GET', 'POST', 'PATCH'] },
  transports: ['websocket', 'polling'],
});

let razorpay = null;
if (process.env.RAZORPAY_KEY_ID && process.env.RAZORPAY_KEY_SECRET) {
  razorpay = new Razorpay({
    key_id: process.env.RAZORPAY_KEY_ID,
    key_secret: process.env.RAZORPAY_KEY_SECRET,
  });
}

const activeChatSessions = new Map();
const liveRooms = new Map();
const kundliCache = new Map();
const kycApplications = []; // Replace with PostgreSQL `astrologer_kyc_applications` in production

app.get('/health', (_req, res) => {
  res.json({
    status: 'ok',
    service: 'Astro With You Multi-Role Engine v2',
    activeChats: activeChatSessions.size,
    activeLiveRooms: liveRooms.size,
    pendingKyc: kycApplications.filter((a) => a.verificationStatus === 'pending').length,
  });
});

// ============================================================================
// ASTROLOGER KYC & ADMIN VERIFICATION APIs
// ============================================================================

app.post('/api/astrologer/register-kyc', (req, res) => {
  const payload = req.body;
  if (!payload.fullName || !payload.email || !payload.panNumber || !payload.aadhaarLast4) {
    return res.status(400).json({ error: 'Missing required KYC fields' });
  }
  const appRecord = {
    id: `kyc_${Date.now()}`,
    ...payload,
    verificationStatus: 'pending',
    adminRemarks: '',
    submittedAt: new Date().toISOString(),
  };
  kycApplications.unshift(appRecord);
  io.emit('admin_kyc_submitted', { id: appRecord.id, fullName: appRecord.fullName });
  return res.status(201).json({ success: true, application: appRecord });
});

app.get('/api/admin/kyc-applications', (_req, res) => {
  res.json({ applications: kycApplications });
});

app.post('/api/admin/kyc-applications/:id/review', (req, res) => {
  const { id } = req.params;
  const { decision, approvedRatePerMin, commissionPercent, remarks } = req.body;
  const record = kycApplications.find((a) => a.id === id);
  if (!record) return res.status(404).json({ error: 'Application not found' });

  record.verificationStatus = decision === 'approved' ? 'approved' : 'rejected';
  record.approvedRatePerMin = approvedRatePerMin ?? record.requestedRatePerMin;
  record.commissionPercent = commissionPercent ?? 40;
  record.adminRemarks = remarks || '';
  record.reviewedAt = new Date().toISOString();

  io.emit('kyc_status_updated', {
    email: record.email,
    status: record.verificationStatus,
    remarks: record.adminRemarks,
  });
  return res.json({ success: true, application: record });
});

// ============================================================================
// WALLET & RAZORPAY APIs
// ============================================================================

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
    return res.json({ verified: true });
  }
  return res.status(400).json({ verified: false, error: 'Invalid payment signature' });
});

app.post('/api/astrology/kundli', async (req, res) => {
  const { birthDate, birthTime, latitude, longitude } = req.body;
  const cacheKey = `${birthDate}_${birthTime}_${Number(latitude).toFixed(2)}_${Number(longitude).toFixed(2)}`;
  if (kundliCache.has(cacheKey)) {
    return res.json({ cached: true, data: kundliCache.get(cacheKey) });
  }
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
// SOCKET.IO REAL-TIME ENGINE
// ============================================================================

io.on('connection', (socket) => {
  socket.on('join_chat', ({ sessionId, userId, astrologerId, ratePerMin, walletBalance, isFreeTrial }) => {
    socket.join(`chat:${sessionId}`);
    if (!activeChatSessions.has(sessionId)) {
      const freeSeconds = 180;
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

      sessionState.timer = setInterval(() => {
        sessionState.elapsedSeconds += 1;
        sessionState.remainingSeconds = Math.max(0, sessionState.remainingSeconds - 1);
        if (!sessionState.isFreeTrial && sessionState.elapsedSeconds % 60 === 0) {
          sessionState.balance = Math.max(0, Number((sessionState.balance - sessionState.ratePerMin).toFixed(2)));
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
    io.to(`chat:${sessionId}`).emit('receive_chat_message', {
      id: `${Date.now()}_${Math.random().toString(36).slice(2, 7)}`,
      sessionId,
      senderRole,
      senderName,
      text,
      timestamp: new Date().toISOString(),
    });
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

  socket.on('join_live_room', ({ roomId, viewerName }) => {
    socket.join(`live:${roomId}`);
    if (!liveRooms.has(roomId)) liveRooms.set(roomId, { viewers: new Set() });
    liveRooms.get(roomId).viewers.add(socket.id);
    io.to(`live:${roomId}`).emit('live_viewer_count', { roomId, count: liveRooms.get(roomId).viewers.size });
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
      io.to(`live:${roomId}`).emit('live_viewer_count', { roomId, count: room.viewers.size });
    }
  });

  socket.on('disconnect', () => {
    for (const [roomId, room] of liveRooms.entries()) {
      if (room.viewers.delete(socket.id)) {
        io.to(`live:${roomId}`).emit('live_viewer_count', { roomId, count: room.viewers.size });
      }
    }
  });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => console.log(`Astro With You Multi-Role Server running on :${PORT}`));
