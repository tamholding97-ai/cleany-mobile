# MO5 — API integration tracker (Cleany app)

## Contact / support channels

| Endpoint (relative to `ApiPath.baseurl`) | Method | Status   | Progress | Next step |
|------------------------------------------|--------|----------|----------|-----------|
| `contact`                                | GET    | Done     | 100%     | App parses `{ "data": [ { "type":"email"|"phone"|"whatsapp", "value": "..." } ] }` **or** a bare JSON array; legacy map under `data` still supported; missing fields use `SupportContactFallback`. |
| `contact`                                | POST   | Documented | —     | Used for **submitting** a message (`email`, `phone`, `message` required per QA). Not wired in this UI. |

Last updated: feature “Contact us” dialog from home `GeneralAppBar`.
