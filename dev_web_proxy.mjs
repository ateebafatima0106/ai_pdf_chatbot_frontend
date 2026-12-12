import http from 'node:http';

const webPort = process.env.FLUTTER_WEB_PORT || '56855';
const allowedOrigins = new Set([
  `http://localhost:${webPort}`,
  `http://127.0.0.1:${webPort}`,
]);

const proxy = http.createServer((request, response) => {
  if (!request.url?.startsWith('/api/v1/')) {
    response.writeHead(404).end();
    return;
  }

  const origin = request.headers.origin;
  if (origin && !allowedOrigins.has(origin)) {
    response.writeHead(403).end();
    return;
  }
  if (origin) {
    response.setHeader('Access-Control-Allow-Origin', origin);
    response.setHeader('Vary', 'Origin');
  }

  if (request.method === 'OPTIONS') {
    response.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    response.setHeader('Access-Control-Allow-Headers', 'Content-Type');
    response.writeHead(204).end();
    return;
  }

  const upstream = http.request({
    hostname: '127.0.0.1',
    port: 8000,
    path: request.url,
    method: request.method,
    headers: { ...request.headers, host: '127.0.0.1:8000' },
  }, (result) => {
    response.writeHead(result.statusCode ?? 502, result.headers);
    result.pipe(response);
  });

  upstream.on('error', () => {
    if (response.headersSent) {
      response.destroy();
      return;
    }
    response.writeHead(503, { 'Content-Type': 'application/json' });
    response.end(JSON.stringify({
      success: false,
      error: { code: 'BACKEND_UNREACHABLE', message: 'Start FastAPI on port 8000 and try again.' },
    }));
  });
  response.on('close', () => {
    if (!response.writableFinished) upstream.destroy();
  });
  request.pipe(upstream);
});

proxy.listen(8001, '127.0.0.1', () => {
  console.log(`Flutter web proxy on http://127.0.0.1:8001 for port ${webPort}`);
});
