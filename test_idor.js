const https = require('http');
const fs = require('fs');

const token = fs.readFileSync('token.txt', 'utf8').trim();

function testBasket(basketId) {
  const options = {
    hostname: 'localhost',
    port: 3000,
    path: `/rest/basket/${basketId}`,
    method: 'GET',
    headers: {
      'Authorization': `Bearer ${token}`,
      'Content-Type': 'application/json'
    }
  };

  return new Promise((resolve, reject) => {
    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', (chunk) => { data += chunk; });
      res.on('end', () => {
        console.log(`\n=== КОШИК ID=${basketId} ===`);
        console.log(`Status: ${res.statusCode}`);
        try {
          const json = JSON.parse(data);
          console.log(JSON.stringify(json, null, 2));
        } catch(e) {
          console.log(data);
        }
        resolve();
      });
    });
    req.on('error', reject);
    req.end();
  });
}

(async () => {
  await testBasket(6);  // Мій кошик
  await testBasket(1);  // Чужий кошик (IDOR test)
  await testBasket(2);  // Ще один чужий кошик
})();
