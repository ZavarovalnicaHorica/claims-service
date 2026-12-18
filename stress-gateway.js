import http from 'k6/http';
import { check, sleep } from 'k6';

const BASE = 'http://9.160.186.175/api';
const CLIENT_COUNT = 12;

const TEMPLATES = {
  CAR: [
    'Minor rear bumper scrape in underground parking.',
    'Front windshield chipped by loose gravel on highway.',
    'Side mirror housing cracked while parked overnight.',
  ],
  HOME: [
    'Kitchen sink pipe leak damaged parquet flooring.',
    'Strong windstorm loosened several roof tiles.',
    'Short circuit damaged hallway wall outlet and plaster.',
  ],
  TRAVEL: [
    'Checked baggage delayed 36 hours on return flight.',
    'Emergency medical clinic visit during trip abroad.',
    'Broken suitcase wheel and frame handled at airport.',
  ],
  HEALTH: [
    'Emergency dental filling required during travel.',
    'Outpatient orthopedic consultation after ankle sprain.',
    'Prescribed physical therapy sessions after knee injury.',
  ],
};

export const options = {
  stages: [
    { duration: '15s', target: 10 },
    { duration: '30s', target: 25 },
    { duration: '15s', target: 0 },
  ],
  thresholds: {
    http_req_failed: ['rate<0.05'],
    http_req_duration: ['p(95)<2000'],
  },
};

export function setup() {
  const today = new Date().toISOString().slice(0, 10);
  const sessions = [];

  for (let i = 1; i <= CLIENT_COUNT; i++) {
    const email = `client${i}@test.com`;
    const loginRes = http.post(
      `${BASE}/auth/login`,
      JSON.stringify({ email, password: 'ClientPass123!' }),
      { headers: { 'Content-Type': 'application/json' } }
    );
    if (loginRes.status !== 200) continue;

    const token = loginRes.json('accessToken');
    const polRes = http.get(`${BASE}/policies`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    if (polRes.status !== 200) continue;

    const policies = (polRes.json() || []).filter(
      (p) => p.validFrom <= today && today <= p.validTo
    );

    if (policies.length > 0) {
      sessions.push({ email, token, policies });
    }
  }

  if (sessions.length === 0) {
    throw new Error('No clients with active policies found. Check auth_staging and policy_staging.');
  }
  return sessions;
}

export default function (sessions) {
  const s = sessions[Math.floor(Math.random() * sessions.length)];
  const policy = s.policies[Math.floor(Math.random() * s.policies.length)];
  const headers = {
    Authorization: `Bearer ${s.token}`,
    'Content-Type': 'application/json',
  };

  const notes = TEMPLATES[policy.type] || TEMPLATES.CAR;
  const desc = notes[Math.floor(Math.random() * notes.length)];
  const amount = Math.round((80 + Math.random() * 1400) * 100) / 100;
  const d = new Date(Date.now() - Math.floor(Math.random() * 14) * 86400000)
    .toISOString()
    .slice(0, 10);

  const createRes = http.post(
    `${BASE}/claims`,
    JSON.stringify({
      policyNumber: policy.number,
      incidentDate: d,
      amount,
      description: `${desc} [LOAD_TEST]`,
      documents: [],
    }),
    { headers }
  );

  const ok = check(createRes, {
    'POST /claims -> 201': (r) => r.status === 201,
  });

  if (ok) {
    const claimId = createRes.json('id');
    const getRes = http.get(`${BASE}/claims/${claimId}`, { headers });
    check(getRes, {
      'GET /claims/{id} -> 200': (r) => r.status === 200,
    });
  }

  sleep(0.5);
}
