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
