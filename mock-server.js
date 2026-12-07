const http = require('http');
const url = require('url');

const PORT = process.env.PORT || 3000;

// Simple JSON response helper
function jsonResponse(res, statusCode, data) {
  res.writeHead(statusCode, { 
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization'
  });
  res.end(JSON.stringify(data));
}

const server = http.createServer((req, res) => {
  const parsedUrl = url.parse(req.url, true);
  const pathname = parsedUrl.pathname;
  const method = req.method;

  console.log(`[${new Date().toISOString()}] ${method} ${pathname}`);

  // CORS preflight
  if (method === 'OPTIONS') {
    res.writeHead(200, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization'
    });
    res.end();
    return;
  }

  // Health check
  if (pathname === '/health' || pathname === '/api/health') {
    return jsonResponse(res, 200, { 
      success: true, 
      status: 'running',
      timestamp: new Date(),
      message: '✅ تهاترکو Mock Server فعال است'
    });
  }

  // Auth - Phone verify
  if (pathname === '/api/auth/phone/verify' && method === 'POST') {
    return jsonResponse(res, 200, { 
      success: true, 
      message: 'OTP تایید شد',
      otp: '123456'
    });
  }

  // Auth - Register
  if (pathname === '/api/auth/register' && method === 'POST') {
    return jsonResponse(res, 201, { 
      success: true, 
      user: { 
        id: 'user-' + Math.random().toString(36).substr(2, 9),
        phone: '09xxxxxxxxx',
        name: 'کاربر تست'
      },
      token: 'mock-jwt-token-' + Date.now()
    });
  }

  // Auth - Login
  if (pathname === '/api/auth/login' && method === 'POST') {
    return jsonResponse(res, 200, { 
      success: true, 
      user: { 
        id: 'user-123',
        phone: '09xxxxxxxxx',
        name: 'کاربر تست'
      },
      token: 'mock-jwt-token'
    });
  }

  // Skills - List
  if (pathname === '/api/skills' && method === 'GET') {
    return jsonResponse(res, 200, { 
      success: true, 
      data: [
        {
          id: 'skill-1',
          title: 'آموزش برنامه‌نویسی',
          category: 'آموزش',
          provider: { id: 'user-1', name: 'علی' },
          proficiency: 'متوسط',
          neighborhood: 'ونک',
          rating: 4.5,
          verified: true
        },
        {
          id: 'skill-2',
          title: 'تعمیر موبایل',
          category: 'تعمیر',
          provider: { id: 'user-2', name: 'محمد' },
          proficiency: 'استاد',
          neighborhood: 'شمیران',
          rating: 4.8,
          verified: true
        }
      ]
    });
  }

  // Swaps - List
  if (pathname === '/api/swaps' && method === 'GET') {
    return jsonResponse(res, 200, { 
      success: true, 
      data: [
        {
          id: 'swap-1',
          requester: { id: 'user-1', name: 'علی' },
          provider: { id: 'user-2', name: 'محمد' },
          status: 'completed',
          coins: 50
        }
      ]
    });
  }

  // Swaps - Create
  if (pathname === '/api/swaps' && method === 'POST') {
    return jsonResponse(res, 201, { 
      success: true, 
      swap: { 
        id: 'swap-' + Date.now(),
        status: 'pending',
        coins: 50
      }
    });
  }

  // Ratings - Get
  if (pathname.match(/^\/api\/ratings\//) && method === 'GET') {
    return jsonResponse(res, 200, { 
      success: true, 
      rating: {
        id: 'rating-1',
        score: 5,
        comment: 'عالی بود!'
      }
    });
  }

  // Ratings - Create
  if (pathname === '/api/ratings' && method === 'POST') {
    return jsonResponse(res, 201, { 
      success: true, 
      rating: { 
        id: 'rating-' + Date.now(),
        score: 5
      }
    });
  }

  // Notifications
  if (pathname === '/api/notifications' && method === 'GET') {
    return jsonResponse(res, 200, { 
      success: true, 
      data: []
    });
  }

  // 404
  jsonResponse(res, 404, { 
    success: false, 
    error: 'Endpoint not found',
    path: pathname 
  });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log('\n╔════════════════════════════════════════╗');
  console.log('║   ✅ تهاترکو Mock Server شروع شد!     ║');
  console.log('╠════════════════════════════════════════╣');
  console.log(`║ 🌐 آدرس: http://localhost:${PORT}         ║`);
  console.log(`║ 📱 Health: http://localhost:${PORT}/health  ║`);
  console.log('║ 🔗 CORS: فعال (تمام منابع)              ║');
  console.log('╚════════════════════════════════════════╝\n');
});

process.on('SIGTERM', () => {
  console.log('\n[⚠️ ] Server متوقف شد');
  server.close();
});
