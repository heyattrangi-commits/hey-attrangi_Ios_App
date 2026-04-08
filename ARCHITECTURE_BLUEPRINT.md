# Aatrangi App - Target Architecture Blueprint

This document gives you a production-friendly architecture plan for your existing app:
- iOS frontend (`SwiftUI`)
- Node.js backend (`Express`)
- Prisma + MongoDB database

It is designed for incremental adoption without breaking current features.

## 1) Target High-Level Architecture

```text
User
  ->
iOS App (SwiftUI Views)
  ->
ViewModels (state + use-cases)
  ->
API Client Layer (APIService, AIService)
  ->
Backend API Gateway (Express Routes)
  ->
Controllers (HTTP concerns only)
  ->
Services (business logic)
  ->
Repositories (Prisma queries)
  ->
MongoDB
```

Response flow:

```text
MongoDB -> Repository -> Service -> Controller -> JSON Response -> APIService -> ViewModel -> UI update
```

---

## 2) Recommended Backend Folder Structure

Current backend mixes route + business logic. Move to modular feature folders.

```text
backend/
  src/
    app.js
    server.js
    config/
      env.js
      constants.js
    middleware/
      auth.middleware.js
      error.middleware.js
      request-id.middleware.js
      logger.middleware.js
      validate.middleware.js
    utils/
      api-error.js
      api-response.js
      async-handler.js
      logger.js
    modules/
      auth/
        auth.routes.js
        auth.controller.js
        auth.service.js
        auth.repository.js
        auth.schema.js
      bookings/
        bookings.routes.js
        bookings.controller.js
        bookings.service.js
        bookings.repository.js
        bookings.schema.js
      moods/
        moods.routes.js
        moods.controller.js
        moods.service.js
        moods.repository.js
        moods.schema.js
      sessions/
        sessions.routes.js
        sessions.controller.js
        sessions.service.js
        sessions.repository.js
      therapists/
        therapists.routes.js
        therapists.controller.js
        therapists.service.js
        therapists.repository.js
      payments/
        payments.routes.js
        payments.controller.js
        payments.service.js
        payments.repository.js
      ai/
        ai.routes.js
        ai.controller.js
        ai.service.js
    db/
      prisma.js
```

### Layer responsibilities

- Routes: map HTTP method/path to controller.
- Controller: parse request, call service, return response.
- Service: implement business rules and orchestration.
- Repository: only database queries.
- Middleware: cross-cutting concerns (auth, validation, logging, errors).

---

## 3) Recommended iOS Folder Structure

Keep your current structure but make feature boundaries stricter.

```text
Aatrangi_IOS/
  App/
    RootView.swift
    MainTabView.swift
    DoctorMainTabView.swift
  Core/
    API/
      APIClient.swift
      AuthAPI.swift
      BookingAPI.swift
      MoodAPI.swift
      SessionAPI.swift
      AIAPI.swift
    Auth/
      KeychainManager.swift
      GoogleAuthService.swift
    State/
      AppState.swift
    Networking/
      APIError.swift
      RequestBuilder.swift
  Features/
    Auth/
      Views/
      ViewModels/
      Models/
    Home/
      Views/
      ViewModels/
    Therapists/
      Views/
      ViewModels/
      Models/
    Mood/
      Views/
      ViewModels/
      Models/
    Sessions/
      Views/
      ViewModels/
      Models/
    Profile/
      Views/
      ViewModels/
      Models/
    AIChat/
      Views/
      ViewModels/
      Models/
```

### Frontend conventions

- `AppState` remains global state (auth + current user).
- Each feature has its own view model (local state).
- API layer split by domain (`AuthAPI`, `BookingAPI`, etc.) to avoid one giant `APIService`.
- Create one unified `APIError` type for better user messages.

---

## 4) Standard API Lifecycle (Target)

```text
Client request
 -> request-id middleware adds x-request-id
 -> logger middleware logs method/path/user-id
 -> auth middleware (if protected)
 -> validation middleware checks payload
 -> controller handles HTTP concerns
 -> service runs business logic
 -> repository queries database
 -> controller sends standardized success response
 -> global error middleware formats errors
```

Standard response shape:

```json
{
  "success": true,
  "data": {},
  "meta": {
    "requestId": "..."
  }
}
```

Standard error shape:

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid payload",
    "details": []
  },
  "meta": {
    "requestId": "..."
  }
}
```

---

## 5) Copy-Ready Backend Template

Use this as the pattern for each feature.

### `bookings.routes.js`

```js
import express from "express";
import { requireAuth } from "../../middleware/auth.middleware.js";
import { validate } from "../../middleware/validate.middleware.js";
import { createBookingSchema } from "./bookings.schema.js";
import * as bookingsController from "./bookings.controller.js";

export const bookingsRouter = express.Router();

bookingsRouter.get("/", requireAuth, bookingsController.listMyBookings);
bookingsRouter.post(
  "/",
  requireAuth,
  validate(createBookingSchema),
  bookingsController.createBooking
);
```

### `bookings.controller.js`

```js
import * as bookingsService from "./bookings.service.js";

export async function listMyBookings(req, res, next) {
  try {
    const result = await bookingsService.listByUser(req.user.sub);
    return res.json({ success: true, data: result });
  } catch (err) {
    return next(err);
  }
}

export async function createBooking(req, res, next) {
  try {
    const result = await bookingsService.create({
      userId: req.user.sub,
      payload: req.body,
      requestMeta: {
        protocol: req.protocol,
        host: req.get("host"),
        userName: req.user.name
      }
    });
    return res.status(201).json({ success: true, data: result });
  } catch (err) {
    return next(err);
  }
}
```

### `bookings.service.js`

```js
import * as bookingsRepo from "./bookings.repository.js";

export async function listByUser(userId) {
  const bookings = await bookingsRepo.findByUserId(userId);
  return bookings.map((b) => ({
    id: b.id,
    therapistId: b.therapistId,
    userId: b.userId,
    reason: b.reason,
    sessionDate: b.sessionDate,
    sessionTime: b.sessionTime,
    price: b.price,
    status: b.status,
    paymentStatus: b.paymentStatus,
    meetingId: b.meetingId,
    meetUrl: b.meetUrl
  }));
}

export async function create({ userId, payload, requestMeta }) {
  const booking = await bookingsRepo.create({
    therapistId: payload.therapistId,
    userId,
    reason: payload.reason,
    sessionDate: payload.sessionDate,
    sessionTime: payload.sessionTime,
    price: payload.price
  });

  const paymentUrl =
    `${requestMeta.protocol}://${requestMeta.host}` +
    `/payments/demo/${booking.id}?user=${encodeURIComponent(String(requestMeta.userName || "User"))}`;

  return {
    id: booking.id,
    therapistId: booking.therapistId,
    userId: booking.userId,
    reason: booking.reason,
    sessionDate: booking.sessionDate,
    sessionTime: booking.sessionTime,
    price: booking.price,
    status: booking.status,
    paymentStatus: booking.paymentStatus,
    paymentUrl
  };
}
```

### `bookings.repository.js`

```js
import { prisma } from "../../db/prisma.js";

export function findByUserId(userId) {
  return prisma.booking.findMany({
    where: { userId },
    orderBy: { createdAt: "desc" }
  });
}

export function create(data) {
  return prisma.booking.create({
    data: {
      ...data,
      status: "PENDING"
    }
  });
}
```

---

## 6) Copy-Ready iOS API Split Template

Instead of a single large `APIService`, use protocol-based APIs.

### `AuthAPI.swift`

```swift
import Foundation

protocol AuthAPIProtocol {
    func login(email: String, password: String, completion: @escaping (Result<(String, User, Bool), Error>) -> Void)
    func signup(name: String, email: String, role: String, phone: String, password: String, age: String, gender: String, completion: @escaping (Result<(User, Bool), Error>) -> Void)
    func fetchMe(completion: @escaping (Result<User, Error>) -> Void)
}

final class AuthAPI: AuthAPIProtocol {
    private let client: APIClient
    init(client: APIClient = .shared) { self.client = client }

    func login(email: String, password: String, completion: @escaping (Result<(String, User, Bool), Error>) -> Void) {
        // Call /auth/login through shared request builder
    }

    func signup(name: String, email: String, role: String, phone: String, password: String, age: String, gender: String, completion: @escaping (Result<(User, Bool), Error>) -> Void) {
        // Call /auth/signup
    }

    func fetchMe(completion: @escaping (Result<User, Error>) -> Void) {
        // Call /auth/me with auth token
    }
}
```

### `BookingViewModel.swift` (target style)

```swift
import Foundation

@MainActor
final class BookingViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var paymentURL: URL?

    private let bookingAPI: BookingAPIProtocol

    init(bookingAPI: BookingAPIProtocol = BookingAPI()) {
        self.bookingAPI = bookingAPI
    }

    func bookSession(therapistId: String, reason: String, date: Date, time: String, price: Double) {
        isLoading = true
        errorMessage = nil

        bookingAPI.createBooking(therapistId: therapistId, reason: reason, sessionDate: date, sessionTime: time, price: price) { [weak self] result in
            guard let self else { return }
            Task { @MainActor in
                self.isLoading = false
                switch result {
                case .success(let response):
                    self.paymentURL = response.paymentURL
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
```

---

## 7) Incremental Migration Plan (Safe, No Big Bang)

### Phase 1: Foundation
- Add common backend middlewares (`error`, `logger`, `request-id`).
- Add shared response/error format.
- Keep existing routes working.

### Phase 2: First Module Refactor
- Refactor only `bookings` to controller/service/repository.
- Keep endpoint paths and response fields unchanged.
- Add regression test for booking create/list.

### Phase 3: Remaining Modules
- Move `auth`, `moods`, `sessions`, `therapists`, `ai`, `payments`.
- Introduce common validation middleware instead of inline validation blocks.

### Phase 4: iOS API Separation
- Split `APIService` into domain APIs.
- Keep old `APIService` as thin adapter until all view models migrate.

### Phase 5: Hardening
- Add rate limiting.
- Add structured logging and metrics.
- Add token refresh flow (optional, then required for scale).

---

## 8) Debugging and Observability Checklist

- Include `x-request-id` in every response.
- Log:
  - request-id
  - user-id
  - route
  - latency
  - status code
- Add health checks:
  - `/health` (app alive)
  - `/health/deps` (db connectivity)
- Add key metrics:
  - login success/failure
  - booking creation count
  - payment confirmation success/failure
  - API p95 latency

---

## 9) Security Hardening Checklist

- Fail startup if `JWT_SECRET` missing in production.
- Restrict CORS to trusted app domains.
- Add rate-limit to:
  - `/auth/login`
  - `/auth/signup`
  - `/ai/chat`
- Validate all IDs and payload boundaries.
- Avoid exposing internal errors to clients; log full details server-side only.

---

## 10) Suggested Next 3 Concrete Tasks

1. Refactor only `bookings` module into controller/service/repository.
2. Add global error + request-id middleware.
3. Split `APIService` into `AuthAPI` + `BookingAPI` first.

This sequence gives immediate clarity for debugging and supports future scaling without risky full rewrite.
