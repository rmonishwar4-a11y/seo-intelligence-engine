# Architecture

The service is a modular monolith with BullMQ workers. PostgreSQL is the source of truth.
Domain mutations are written with their `OutboxEvent` in the same transaction. The outbox relay
publishes event envelopes to Redis while consumers enforce idempotency in `ProcessedEvent`.

Layer boundaries:

- Transport: NestJS controllers, DTOs, guards, filters, and interceptors.
- Application: use cases, authorization, and transactions.
- Domain: deterministic rules, state transitions, and event definitions.
- Infrastructure: Prisma, Redis, queues, logging, and provider adapters.
- Workers: isolated BullMQ processors and outbox relay.
