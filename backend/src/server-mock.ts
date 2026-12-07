// Mock server for deployment testing (bypasses all missing dependencies)
import express from 'express';

const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());

// Health check
app.get('/health', (req, res) => {
  res.json({ success: true, status: 'running', timestamp: new Date() });
});

// Mock auth endpoints
app.post('/api/auth/phone/verify', (req, res) => {
  res.json({ success: true, message: 'OTP verified' });
});

app.post('/api/auth/register', (req, res) => {
  res.json({ success: true, user: { id: 'user-123' } });
});

// Mock skills endpoint
app.get('/api/skills', (req, res) => {
  res.json({ success: true, data: [] });
});

// Mock swaps endpoint
app.get('/api/swaps', (req, res) => {
  res.json({ success: true, data: [] });
});

app.post('/api/swaps', (req, res) => {
  res.status(201).json({ success: true, swap: { id: 'swap-123' } });
});

app.listen(PORT, () => {
  console.log(`[✓] Mock Backend Server running on port ${PORT}`);
  console.log(`[✓] Health check: http://localhost:${PORT}/health`);
});

export default app;
