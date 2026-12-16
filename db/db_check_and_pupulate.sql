-- Run against: claims_staging
DO $$
BEGIN
    IF to_regclass('public.claims') IS NULL
       OR to_regclass('public.claim_documents') IS NULL
       OR to_regclass('public.claim_history') IS NULL
       OR to_regclass('public.claim_number_seq') IS NULL THEN
        RAISE EXCEPTION 'ClaimsService schema is missing in claims_staging. Start claims-service once against an empty DB first.';
    END IF;
END $$;

BEGIN;

INSERT INTO claims (
    id, customer_id, claimant, policy_number, type, incident_date, amount, currency, description,
    status, analysis_round,
    risk_score, risk_reasons, agents, recommendation_action, recommendation_summary, recommendation_automatic, analyzed_at,
    review_id, review_decision, review_comment, reviewer_id, reviewer_name, reviewed_at,
    closed_at, created_at, updated_at, history_count, version
)
VALUES
(
    'CLM-1001', '40000000-0000-0000-0000-000000000001', 'client1@test.com', 'POL-CAR-1001', 'CAR',
    CURRENT_DATE - 10, 250.00, 'EUR', 'Cracked passenger side mirror in parking garage.',
    'Approved', 1,
    0.12, '{}'::text[], '[]', 'Approve', 'Low amount, low risk, invoice attached.', TRUE, NOW() - INTERVAL '9 days',
    NULL, NULL, NULL, NULL, NULL, NULL,
    NOW() - INTERVAL '9 days', NOW() - INTERVAL '10 days', NOW() - INTERVAL '9 days', 5, 2
),
(
    'CLM-1002', '40000000-0000-0000-0000-000000000002', 'client2@test.com', 'POL-CAR-1002', 'CAR',
    CURRENT_DATE - 7, 1450.00, 'EUR', 'Rear bumper and taillight damage from minor collision.',
    'NeedsReview', 1,
    0.42, ARRAY['Amount exceeds auto-approval limit (300 EUR)', 'Risk score above 0.20']::text[], '[]', 'Review', 'Recommend manual inspection of repair quote.', FALSE, NOW() - INTERVAL '6 days',
    NULL, NULL, NULL, NULL, NULL, NULL,
    NULL, NOW() - INTERVAL '7 days', NOW() - INTERVAL '6 days', 5, 2
),
(
    'CLM-1003', '40000000-0000-0000-0000-000000000003', 'client3@test.com', 'POL-HOME-1003', 'HOME',
    CURRENT_DATE - 6, 3200.00, 'EUR', 'Burst kitchen pipe damaged hardwood floor and cabinets.',
    'NeedsReview', 1,
    0.65, ARRAY['High claimed amount', 'Plumbing inspection report needed']::text[], '[]', 'Review', 'Verify plumber invoice and photos.', FALSE, NOW() - INTERVAL '5 days',
    NULL, NULL, NULL, NULL, NULL, NULL,
    NULL, NOW() - INTERVAL '6 days', NOW() - INTERVAL '5 days', 5, 2
),
(
    'CLM-1004', '40000000-0000-0000-0000-000000000004', 'client4@test.com', 'POL-TRAVEL-1004', 'TRAVEL',
    CURRENT_DATE - 5, 480.00, 'EUR', 'Delayed checked luggage on return flight; essential clothing purchased.',
    'NeedsInfo', 1,
    0.31, ARRAY['Missing airline PIR confirmation']::text[], '[]', 'Review', 'Airline confirmation document missing.', FALSE, NOW() - INTERVAL '4 days',
    'REV-1004', 'NeedsInfo', 'Please upload the official airline PIR report.', '30000000-0000-0000-0000-000000000001', 'reviewer1@test.com', NOW() - INTERVAL '3 days',
    NULL, NOW() - INTERVAL '5 days', NOW() - INTERVAL '3 days', 6, 3
),
(
    'CLM-1005', '40000000-0000-0000-0000-000000000005', 'client5@test.com', 'POL-HEALTH-1005', 'HEALTH',
    CURRENT_DATE - 2, 190.00, 'EUR', 'Emergency dental filling while travelling.',
    'Submitted', 1,
    NULL, '{}'::text[], '[]', NULL, NULL, FALSE, NULL,
    NULL, NULL, NULL, NULL, NULL, NULL,
    NULL, NOW() - INTERVAL '2 days', NOW() - INTERVAL '2 days', 2, 1
),
(
    'CLM-1006', '40000000-0000-0000-0000-000000000006', 'client6@test.com', 'POL-CAR-1006', 'CAR',
    CURRENT_DATE - 1, 890.00, 'EUR', 'Windshield cracked by gravel on highway.',
    'Submitted', 1,
    NULL, '{}'::text[], '[]', NULL, NULL, FALSE, NULL,
    NULL, NULL, NULL, NULL, NULL, NULL,
    NULL, NOW() - INTERVAL '1 day', NOW() - INTERVAL '1 day', 2, 1
),
(
    'CLM-1007', '40000000-0000-0000-0000-000000000007', 'client7@test.com', 'POL-HOME-1007', 'HOME',
    CURRENT_DATE - 14, 2100.00, 'EUR', 'Storm wind tore off several roof tiles.',
    'Approved', 1,
    0.24, ARRAY['Amount exceeds auto-approval limit (300 EUR)']::text[], '[]', 'Approve', 'Weather event verified; quote matches market rates.', FALSE, NOW() - INTERVAL '13 days',
    'REV-1007', 'Approved', 'Roofing invoice and storm report verified.', '30000000-0000-0000-0000-000000000001', 'reviewer1@test.com', NOW() - INTERVAL '12 days',
    NOW() - INTERVAL '12 days', NOW() - INTERVAL '14 days', NOW() - INTERVAL '12 days', 7, 3
),
(
    'CLM-1008', '40000000-0000-0000-0000-000000000008', 'client8@test.com', 'POL-TRAVEL-1008', 'TRAVEL',
    CURRENT_DATE - 12, 1800.00, 'EUR', 'Cancelled hotel booking due to schedule change.',
    'Rejected', 1,
    0.82, ARRAY['Voluntary cancellation not covered', 'High risk score']::text[], '[]', 'Reject', 'Policy excludes non-medical voluntary cancellations.', FALSE, NOW() - INTERVAL '11 days',
    'REV-1008', 'Rejected', 'Not covered under travel policy terms.', '30000000-0000-0000-0000-000000000002', 'reviewer2@test.com', NOW() - INTERVAL '10 days',
    NOW() - INTERVAL '10 days', NOW() - INTERVAL '12 days', NOW() - INTERVAL '10 days', 7, 3
),
(
    'CLM-1009', '40000000-0000-0000-0000-000000000009', 'client9@test.com', 'POL-HEALTH-1009', 'HEALTH',
    CURRENT_DATE - 4, 640.00, 'EUR', 'Physical therapy sessions following knee sprain.',
    'NeedsReview', 1,
    0.28, ARRAY['Amount exceeds auto-approval limit (300 EUR)']::text[], '[]', 'Approve', 'Medical referral attached; requires employee sign-off.', FALSE, NOW() - INTERVAL '3 days',
    NULL, NULL, NULL, NULL, NULL, NULL,
    NULL, NOW() - INTERVAL '4 days', NOW() - INTERVAL '3 days', 5, 2
),
(
    'CLM-1010', '40000000-0000-0000-0000-000000000010', 'client10@test.com', 'POL-CAR-1010', 'CAR',
    CURRENT_DATE - 3, 5400.00, 'EUR', 'Front fender and suspension damage after hitting curb.',
    'NeedsInfo', 1,
    0.78, ARRAY['High repair cost', 'Police report missing']::text[], '[]', 'Review', 'Need police report and workshop estimate.', FALSE, NOW() - INTERVAL '2 days',
    'REV-1010', 'NeedsInfo', 'Upload police report and itemized garage estimate.', '30000000-0000-0000-0000-000000000002', 'reviewer2@test.com', NOW() - INTERVAL '1 day',
    NULL, NOW() - INTERVAL '3 days', NOW() - INTERVAL '1 day', 6, 3
)
ON CONFLICT (id) DO NOTHING;

-- Advance sequence so next API-submitted claim starts at CLM-1011
SELECT setval('claim_number_seq', GREATEST((SELECT last_value FROM claim_number_seq), 1010), true);

-- Seed linked claim_documents (matching deterministic document IDs & names for documents_staging later)
INSERT INTO claim_documents (id, claim_id, position, name, document_id, uploaded_at, uploaded_by_id)
VALUES
('c0000000-0000-0000-0000-000000000001'::uuid, 'CLM-1001', 1, 'mirror-invoice-clm-1001.txt',       'd0000000-0000-0000-0000-000000000001', NOW() - INTERVAL '10 days', '40000000-0000-0000-0000-000000000001'),
('c0000000-0000-0000-0000-000000000002'::uuid, 'CLM-1002', 1, 'bumper-quote-clm-1002.txt',         'd0000000-0000-0000-0000-000000000002', NOW() - INTERVAL '7 days',  '40000000-0000-0000-0000-000000000002'),
('c0000000-0000-0000-0000-000000000003'::uuid, 'CLM-1002', 2, 'accident-statement-clm-1002.txt',   'd0000000-0000-0000-0000-000000000003', NOW() - INTERVAL '7 days',  '40000000-0000-0000-0000-000000000002'),
('c0000000-0000-0000-0000-000000000004'::uuid, 'CLM-1003', 1, 'plumber-report-clm-1003.txt',       'd0000000-0000-0000-0000-000000000004', NOW() - INTERVAL '6 days',  '40000000-0000-0000-0000-000000000003'),
('c0000000-0000-0000-0000-000000000005'::uuid, 'CLM-1004', 1, 'clothing-receipts-clm-1004.txt',    'd0000000-0000-0000-0000-000000000005', NOW() - INTERVAL '5 days',  '40000000-0000-0000-0000-000000000004'),
('c0000000-0000-0000-0000-000000000006'::uuid, 'CLM-1005', 1, 'dental-invoice-clm-1005.txt',       'd0000000-0000-0000-0000-000000000006', NOW() - INTERVAL '2 days',  '40000000-0000-0000-0000-000000000005'),
('c0000000-0000-0000-0000-000000000007'::uuid, 'CLM-1006', 1, 'windshield-estimate-clm-1006.txt',  'd0000000-0000-0000-0000-000000000007', NOW() - INTERVAL '1 day',   '40000000-0000-0000-0000-000000000006'),
('c0000000-0000-0000-0000-000000000008'::uuid, 'CLM-1006', 2, 'highway-photo-note-clm-1006.txt',   'd0000000-0000-0000-0000-000000000008', NOW() - INTERVAL '1 day',   '40000000-0000-0000-0000-000000000006'),
('c0000000-0000-0000-0000-000000000009'::uuid, 'CLM-1007', 1, 'roof-repair-invoice-clm-1007.txt',  'd0000000-0000-0000-0000-000000000009', NOW() - INTERVAL '14 days', '40000000-0000-0000-0000-000000000007'),
('c0000000-0000-0000-0000-000000000010'::uuid, 'CLM-1008', 1, 'hotel-receipt-clm-1008.txt',        'd0000000-0000-0000-0000-000000000010', NOW() - INTERVAL '12 days', '40000000-0000-0000-0000-000000000008'),
('c0000000-0000-0000-0000-000000000011'::uuid, 'CLM-1009', 1, 'physio-referral-clm-1009.txt',      'd0000000-0000-0000-0000-000000000011', NOW() - INTERVAL '4 days',  '40000000-0000-0000-0000-000000000009'),
('c0000000-0000-0000-0000-000000000012'::uuid, 'CLM-1010', 1, 'tow-receipt-clm-1010.txt',          'd0000000-0000-0000-0000-000000000012', NOW() - INTERVAL '3 days',  '40000000-0000-0000-0000-000000000010')
ON CONFLICT (id) DO NOTHING;

-- Seed claim_history entries (matching history_count on each claim)
INSERT INTO claim_history (claim_id, seq, at, event, actor, text, customer_visible)
VALUES
('CLM-1001', 1, NOW() - INTERVAL '10 days', 'claim.submitted.v1',              'client1@test.com',   'Claim submitted for 250.00 EUR.', TRUE),
('CLM-1001', 2, NOW() - INTERVAL '10 days', 'document.added.v1',               'client1@test.com',   'Added: mirror-invoice-clm-1001.txt.', TRUE),
('CLM-1001', 3, NOW() - INTERVAL '9 days',  'risk.assessed',                   'RiskService',        'Risk score 0.12.', FALSE),
('CLM-1001', 4, NOW() - INTERVAL '9 days',  'claim.recommendation.created.v1', 'AgentService',       'Low amount, low risk, invoice attached.', FALSE),
('CLM-1001', 5, NOW() - INTERVAL '9 days',  'claim.status.changed',            'ClaimsService',      'Approved automatically.', TRUE),

('CLM-1002', 1, NOW() - INTERVAL '7 days',  'claim.submitted.v1',              'client2@test.com',   'Claim submitted for 1,450.00 EUR.', TRUE),
('CLM-1002', 2, NOW() - INTERVAL '7 days',  'document.added.v1',               'client2@test.com',   'Added: bumper-quote-clm-1002.txt, accident-statement-clm-1002.txt.', TRUE),
('CLM-1002', 3, NOW() - INTERVAL '6 days',  'risk.assessed',                   'RiskService',        'Risk score 0.42.', FALSE),
('CLM-1002', 4, NOW() - INTERVAL '6 days',  'claim.recommendation.created.v1', 'AgentService',       'Recommend manual inspection of repair quote.', FALSE),
('CLM-1002', 5, NOW() - INTERVAL '6 days',  'review.requested.v1',             'ClaimsService',      'Sent to an employee for review.', TRUE),

('CLM-1003', 1, NOW() - INTERVAL '6 days',  'claim.submitted.v1',              'client3@test.com',   'Claim submitted for 3,200.00 EUR.', TRUE),
('CLM-1003', 2, NOW() - INTERVAL '6 days',  'document.added.v1',               'client3@test.com',   'Added: plumber-report-clm-1003.txt.', TRUE),
('CLM-1003', 3, NOW() - INTERVAL '5 days',  'risk.assessed',                   'RiskService',        'Risk score 0.65.', FALSE),
('CLM-1003', 4, NOW() - INTERVAL '5 days',  'claim.recommendation.created.v1', 'AgentService',       'Verify plumber invoice and photos.', FALSE),
('CLM-1003', 5, NOW() - INTERVAL '5 days',  'review.requested.v1',             'ClaimsService',      'Sent to an employee for review.', TRUE),

('CLM-1004', 1, NOW() - INTERVAL '5 days',  'claim.submitted.v1',              'client4@test.com',   'Claim submitted for 480.00 EUR.', TRUE),
('CLM-1004', 2, NOW() - INTERVAL '5 days',  'document.added.v1',               'client4@test.com',   'Added: clothing-receipts-clm-1004.txt.', TRUE),
('CLM-1004', 3, NOW() - INTERVAL '4 days',  'risk.assessed',                   'RiskService',        'Risk score 0.31.', FALSE),
('CLM-1004', 4, NOW() - INTERVAL '4 days',  'claim.recommendation.created.v1', 'AgentService',       'Airline confirmation document missing.', FALSE),
('CLM-1004', 5, NOW() - INTERVAL '4 days',  'review.requested.v1',             'ClaimsService',      'Sent to an employee for review.', TRUE),
('CLM-1004', 6, NOW() - INTERVAL '3 days',  'review.completed.v1',             'reviewer1@test.com', 'Asked the customer for more documents. Please upload the official airline PIR report.', TRUE),

('CLM-1005', 1, NOW() - INTERVAL '2 days',  'claim.submitted.v1',              'client5@test.com',   'Claim submitted for 190.00 EUR.', TRUE),
('CLM-1005', 2, NOW() - INTERVAL '2 days',  'document.added.v1',               'client5@test.com',   'Added: dental-invoice-clm-1005.txt.', TRUE),

('CLM-1006', 1, NOW() - INTERVAL '1 day',   'claim.submitted.v1',              'client6@test.com',   'Claim submitted for 890.00 EUR.', TRUE),
('CLM-1006', 2, NOW() - INTERVAL '1 day',   'document.added.v1',               'client6@test.com',   'Added: windshield-estimate-clm-1006.txt, highway-photo-note-clm-1006.txt.', TRUE),

('CLM-1007', 1, NOW() - INTERVAL '14 days', 'claim.submitted.v1',              'client7@test.com',   'Claim submitted for 2,100.00 EUR.', TRUE),
('CLM-1007', 2, NOW() - INTERVAL '14 days', 'document.added.v1',               'client7@test.com',   'Added: roof-repair-invoice-clm-1007.txt.', TRUE),
('CLM-1007', 3, NOW() - INTERVAL '13 days', 'risk.assessed',                   'RiskService',        'Risk score 0.24.', FALSE),
('CLM-1007', 4, NOW() - INTERVAL '13 days', 'claim.recommendation.created.v1', 'AgentService',       'Weather event verified; quote matches market rates.', FALSE),
('CLM-1007', 5, NOW() - INTERVAL '13 days', 'review.requested.v1',             'ClaimsService',      'Sent to an employee for review.', TRUE),
('CLM-1007', 6, NOW() - INTERVAL '12 days', 'review.completed.v1',             'reviewer1@test.com', 'Approved. Roofing invoice and storm report verified.', TRUE),
('CLM-1007', 7, NOW() - INTERVAL '12 days', 'claim.status.changed',            'ClaimsService',      'Final status: approved.', TRUE),

('CLM-1008', 1, NOW() - INTERVAL '12 days', 'claim.submitted.v1',              'client8@test.com',   'Claim submitted for 1,800.00 EUR.', TRUE),
('CLM-1008', 2, NOW() - INTERVAL '12 days', 'document.added.v1',               'client8@test.com',   'Added: hotel-receipt-clm-1008.txt.', TRUE),
('CLM-1008', 3, NOW() - INTERVAL '11 days', 'risk.assessed',                   'RiskService',        'Risk score 0.82.', FALSE),
('CLM-1008', 4, NOW() - INTERVAL '11 days', 'claim.recommendation.created.v1', 'AgentService',       'Policy excludes non-medical voluntary cancellations.', FALSE),
('CLM-1008', 5, NOW() - INTERVAL '11 days', 'review.requested.v1',             'ClaimsService',      'Sent to an employee for review.', TRUE),
('CLM-1008', 6, NOW() - INTERVAL '10 days', 'review.completed.v1',             'reviewer2@test.com', 'Rejected. Not covered under travel policy terms.', TRUE),
('CLM-1008', 7, NOW() - INTERVAL '10 days', 'claim.status.changed',            'ClaimsService',      'Final status: rejected.', TRUE),

('CLM-1009', 1, NOW() - INTERVAL '4 days',  'claim.submitted.v1',              'client9@test.com',   'Claim submitted for 640.00 EUR.', TRUE),
('CLM-1009', 2, NOW() - INTERVAL '4 days',  'document.added.v1',               'client9@test.com',   'Added: physio-referral-clm-1009.txt.', TRUE),
('CLM-1009', 3, NOW() - INTERVAL '3 days',  'risk.assessed',                   'RiskService',        'Risk score 0.28.', FALSE),
('CLM-1009', 4, NOW() - INTERVAL '3 days',  'claim.recommendation.created.v1', 'AgentService',       'Medical referral attached; requires employee sign-off.', FALSE),
('CLM-1009', 5, NOW() - INTERVAL '3 days',  'review.requested.v1',             'ClaimsService',      'Sent to an employee for review.', TRUE),

('CLM-1010', 1, NOW() - INTERVAL '3 days',  'claim.submitted.v1',              'client10@test.com',  'Claim submitted for 5,400.00 EUR.', TRUE),
('CLM-1010', 2, NOW() - INTERVAL '3 days',  'document.added.v1',               'client10@test.com',  'Added: tow-receipt-clm-1010.txt.', TRUE),
('CLM-1010', 3, NOW() - INTERVAL '2 days',  'risk.assessed',                   'RiskService',        'Risk score 0.78.', FALSE),
('CLM-1010', 4, NOW() - INTERVAL '2 days',  'claim.recommendation.created.v1', 'AgentService',       'Need police report and workshop estimate.', FALSE),
('CLM-1010', 5, NOW() - INTERVAL '2 days',  'review.requested.v1',             'ClaimsService',      'Sent to an employee for review.', TRUE),
('CLM-1010', 6, NOW() - INTERVAL '1 day',   'review.completed.v1',             'reviewer2@test.com', 'Asked the customer for more documents. Upload police report and itemized garage estimate.', TRUE)
ON CONFLICT (claim_id, seq) DO NOTHING;

COMMIT;

-- Quick verify
SELECT id, claimant, type, amount, status, history_count FROM claims ORDER BY id;