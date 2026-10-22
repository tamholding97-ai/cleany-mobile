# MO5 — Technical notes (Cleany)

## Contact us (home app bar)

### Why this structure

- **Clean Architecture**: `ContactRemoteDataSource` talks to HTTP only; `ContactRepository` maps errors to `Either<Failure, …>`; `FetchContactChannelsUseCase` is the single entry for the presentation layer. The UI dialog does not import Dio or know about status codes beyond what the use case returns.
- **Entity vs model**: `AppContactChannels` stays free of JSON keys. `AppContactChannelsModel.fromResponse` accepts a JSON **array** of `{ type, value }` (e.g. `email`, `phone`, `whatsapp`), or legacy `{ data: { email, phone } }`, and applies `SupportContactFallback` only for missing fields.

### Data flow

1. User taps the circular **support** action on `GeneralAppBar` (next to **notifications**) → `showContactUsDialog(context)`.
2. `ContactUsDialog` runs `getIt<FetchContactChannelsUseCase>().call()`.
3. Repository calls the remote source: **GET** `contact` with `skipAuth: true`.
4. If Laravel responds **405** (“GET method is not supported”), the data source returns `AppContactChannelsModel.fallback()` so the feature still works until GET is implemented.
5. Parsed `email` opens `mailto:`; `phone` / WhatsApp digits open `https://wa.me/<digits>`.

### Decoupling

- Launching URLs lives in the dialog; fetching lives in domain/data. Adding a “send message” form later can reuse the same repository and add a **POST** method on the data source without changing the entity.
