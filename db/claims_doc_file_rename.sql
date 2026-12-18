-- Run against: claims_staging
BEGIN;

UPDATE claim_documents SET name = 'mirror-invoice-clm-1001.pdf',         document_id = 'd0000000-0000-0000-0000-000000000001' WHERE claim_id = 'CLM-1001' AND position = 1;
UPDATE claim_documents SET name = 'bumper-quote-clm-1002.pdf',           document_id = 'd0000000-0000-0000-0000-000000000002' WHERE claim_id = 'CLM-1002' AND position = 1;
UPDATE claim_documents SET name = 'bumper-damage-photo-clm-1002.png',    document_id = 'd0000000-0000-0000-0000-000000000003' WHERE claim_id = 'CLM-1002' AND position = 2;
UPDATE claim_documents SET name = 'plumber-report-clm-1003.pdf',         document_id = 'd0000000-0000-0000-0000-000000000004' WHERE claim_id = 'CLM-1003' AND position = 1;
UPDATE claim_documents SET name = 'clothing-receipts-clm-1004.pdf',      document_id = 'd0000000-0000-0000-0000-000000000005' WHERE claim_id = 'CLM-1004' AND position = 1;
UPDATE claim_documents SET name = 'dental-invoice-clm-1005.pdf',         document_id = 'd0000000-0000-0000-0000-000000000006' WHERE claim_id = 'CLM-1005' AND position = 1;
UPDATE claim_documents SET name = 'windshield-estimate-clm-1006.pdf',    document_id = 'd0000000-0000-0000-0000-000000000007' WHERE claim_id = 'CLM-1006' AND position = 1;
UPDATE claim_documents SET name = 'windshield-crack-photo-clm-1006.png', document_id = 'd0000000-0000-0000-0000-000000000008' WHERE claim_id = 'CLM-1006' AND position = 2;
UPDATE claim_documents SET name = 'roof-repair-invoice-clm-1007.pdf',    document_id = 'd0000000-0000-0000-0000-000000000009' WHERE claim_id = 'CLM-1007' AND position = 1;
UPDATE claim_documents SET name = 'hotel-receipt-clm-1008.pdf',          document_id = 'd0000000-0000-0000-0000-000000000010' WHERE claim_id = 'CLM-1008' AND position = 1;
UPDATE claim_documents SET name = 'physio-referral-clm-1009.pdf',        document_id = 'd0000000-0000-0000-0000-000000000011' WHERE claim_id = 'CLM-1009' AND position = 1;
UPDATE claim_documents SET name = 'fender-damage-photo-clm-1010.png',    document_id = 'd0000000-0000-0000-0000-000000000012' WHERE claim_id = 'CLM-1010' AND position = 1;

-- Optional: keep timeline history text in sync too
UPDATE claim_history SET text = 'Added: mirror-invoice-clm-1001.pdf.'                                       WHERE claim_id = 'CLM-1001' AND seq = 2;
UPDATE claim_history SET text = 'Added: bumper-quote-clm-1002.pdf, bumper-damage-photo-clm-1002.png.'      WHERE claim_id = 'CLM-1002' AND seq = 2;
UPDATE claim_history SET text = 'Added: plumber-report-clm-1003.pdf.'                                      WHERE claim_id = 'CLM-1003' AND seq = 2;
UPDATE claim_history SET text = 'Added: clothing-receipts-clm-1004.pdf.'                                   WHERE claim_id = 'CLM-1004' AND seq = 2;
UPDATE claim_history SET text = 'Added: dental-invoice-clm-1005.pdf.'                                      WHERE claim_id = 'CLM-1005' AND seq = 2;
UPDATE claim_history SET text = 'Added: windshield-estimate-clm-1006.pdf, windshield-crack-photo-clm-1006.png.' WHERE claim_id = 'CLM-1006' AND seq = 2;
UPDATE claim_history SET text = 'Added: roof-repair-invoice-clm-1007.pdf.'                                 WHERE claim_id = 'CLM-1007' AND seq = 2;
UPDATE claim_history SET text = 'Added: hotel-receipt-clm-1008.pdf.'                                       WHERE claim_id = 'CLM-1008' AND seq = 2;
UPDATE claim_history SET text = 'Added: physio-referral-clm-1009.pdf.'                                     WHERE claim_id = 'CLM-1009' AND seq = 2;
UPDATE claim_history SET text = 'Added: fender-damage-photo-clm-1010.png.'                                 WHERE claim_id = 'CLM-1010' AND seq = 2;

COMMIT;

SELECT claim_id, position, name, document_id
FROM claim_documents
ORDER BY claim_id, position;