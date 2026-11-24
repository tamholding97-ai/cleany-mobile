# E2E live writes (test customer, 20 Nov 2026)

- 20 Nov 03:45 Address ADD: 'QAVilla' (Other, villa, zone 3 street 820 bldg 15) via Home location sheet > Add new address
- 20 Nov 03:47 Address EDIT: name QAVilla -> QAVillaTwo
- 20 Nov 03:49 Shop ORDER placed: Fabric Softener x1, QAR 38 (cash), Home, today 2-6 PM -> CS-2026-0159
- 20 Nov 03:50 Shop ORDER CS-2026-0159 cancelled by customer (clean)
- 20 Nov 03:58 (unintended, bug) picking Office in booking step 3 Change set the account default to Office; picking Home again restored it
- 20 Nov 04:03 BOOKING CLN-40102 Sidra, Regular home cleaning 1/1, Home, Sun 22 Nov morning, QAR 113.25 cash (estimate matched /estimate)
- 20 Nov 04:16 BOOKING CLN-40103 Cleany quotation, AC servicing and cleaning, Home, Sun 22 Nov afternoon (Cleany: no customer cancel path in app; left for the Cleany admin)
- 20 Nov 04:24 CANCELLATION REQUEST on CLN-40102 (Booked by mistake) — awaiting Sidra admin
- 20 Nov 04:29 Address DELETE: QAVillaTwo removed (clean; 2 addresses left, Home default)
- 20 Nov 04:34 SUPPORT REQUEST created: The app, 'QA e2e test request please close'
- 20 Nov 04:38 SR-1003 first reply attempt: not sent (app ANR'd under host CPU load 23; app was reinstalled)
- 20 Nov 04:50 SR-1003 reply sent ('RReply test', emulator IME doubled the R)

Open at the end: CLN-40102 cancellation request (needs the Sidra admin to accept), CLN-40103 quotation (Cleany booking: the app offers no customer cancel; the Cleany admin should decline/close it), SR-1003 (support should close it). Account default address restored to Home.

## Shop live check (24 Nov, branch `shop`, release build)

| Time (Qatar) | Account | What | Clean-up |
|---|---|---|---|
| 24 Nov 15:07 | Customer +974 5512 3456 | Shop order CS-2026-0163: Dishwashing Liquid ×1, QAR 22, cash, today 6–9 PM, Home | Delivered below |
| 24 Nov 15:08 | Partner API ops@cleany.qa | CS-2026-0163 accepted, given to Ana Reyes (E1003), ready | Delivered below |
| 24 Nov 15:09 | Partner API E1003 | CS-2026-0163 picked up | Delivered below |
| 24 Nov 15:10 | Partner API E1003 | CS-2026-0163 on the way | Delivered below |
| 24 Nov 15:09–15:11 | Partner API E1003 | 4 driver positions (POST /staff/position) near The Pearl to test the live map | None needed |
| 24 Nov 15:13 | Partner API E1003 | CS-2026-0163 delivery photo (plain blue test image) and delivered, QAR 22 cash collected | Done |
| 24 Nov 15:15 | Customer +974 5512 3456 | Return RT-2026-0001 on CS-2026-0163 (1 × Dishwashing Liquid, damaged, 1 test photo) | Cancelled below |
| 24 Nov 15:20 | Customer +974 5512 3456 | RT-2026-0001 cancelled from the app | Done |
