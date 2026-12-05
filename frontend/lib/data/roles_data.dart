import 'dart:math' as math;

import '../models/skillora_models.dart';

const List<RoleTrack> kRoleTracks = [
  RoleTrack(
    id: RoleId.frontendDeveloper,
    name: 'Frontend Developer',
    shortLabel: 'Frontend',
    benchmarkSummary:
        'Frontend engineering roles prioritize semantic HTML/CSS, modern TypeScript + React architecture, state management, automated testing, and Core Web Vitals optimization.',
    jobCountLabel: 'Calibrated against 142 tech unicorn job requirements.',
    weeklyInsight:
        'Frontend candidates with TypeScript generics proficiency pass round-two screens 42% faster.',
    competencies: [
      Competency(
        id: 'fe-js',
        name: 'JavaScript',
        category: 'Languages & Core Runtime',
        currentScore: 92,
        targetScore: 90,
        summary: 'ES6+, Async, V8 event loop',
        keywords: ['javascript', 'es6', 'async', 'await', 'promises', 'closures', 'event loop', 'dom'],
      ),
      Competency(
        id: 'fe-react',
        name: 'React',
        category: 'Core Frameworks & Hooks',
        currentScore: 78,
        targetScore: 85,
        summary: 'Component lifecycle, custom hooks',
        keywords: ['react', 'hooks', 'useeffect', 'usememo', 'concurrent', 'jsx', 'components', 'context'],
      ),
      Competency(
        id: 'fe-css',
        name: 'CSS & Responsive Layout',
        category: 'UI Engineering',
        currentScore: 82,
        targetScore: 85,
        summary: 'Flexbox, CSS Grid, Tailwind',
        keywords: ['css', 'tailwind', 'flexbox', 'grid', 'responsive', 'scss', 'sass', 'layout'],
      ),
      Competency(
        id: 'fe-ts',
        name: 'TypeScript',
        category: 'Languages & Typing Systems',
        currentScore: 70,
        targetScore: 85,
        summary: 'Generics, utility types',
        keywords: ['typescript', 'generics', 'types', 'interfaces', 'strict', 'zod', 'inference'],
      ),
      Competency(
        id: 'fe-state',
        name: 'State Management',
        category: 'Redux Toolkit / Zustand',
        currentScore: 60,
        targetScore: 80,
        summary: 'Store architecture, async thunks',
        keywords: ['redux', 'zustand', 'state', 'tanstack', 'react query', 'store', 'cache', 'optimistic'],
      ),
      Competency(
        id: 'fe-perf',
        name: 'Web Vitals & Perf',
        category: 'LCP, INP, CLS & Bundling',
        currentScore: 55,
        targetScore: 80,
        summary: 'Lazy loading, chunk splitting',
        keywords: ['performance', 'web vitals', 'lcp', 'cls', 'inp', 'lighthouse', 'lazy', 'code splitting', 'memo'],
      ),
      Competency(
        id: 'fe-a11y',
        name: 'Web Accessibility (WCAG)',
        category: 'UI Engineering & a11y',
        currentScore: 45,
        targetScore: 75,
        summary: 'ARIA roles & keyboard navigation',
        keywords: ['accessibility', 'wcag', 'a11y', 'aria', 'keyboard', 'screen reader', 'focus', 'semantic'],
      ),
      Competency(
        id: 'fe-test',
        name: 'Automated Testing',
        category: 'Jest, RTL, Playwright',
        currentScore: 40,
        targetScore: 75,
        summary: 'Integration & unit coverage',
        keywords: ['jest', 'vitest', 'testing library', 'playwright', 'cypress', 'unit test', 'e2e', 'integration'],
      ),
      Competency(
        id: 'fe-ci',
        name: 'Build Tools & CI',
        category: 'Vite, Webpack, GitHub Actions',
        currentScore: 80,
        targetScore: 75,
        summary: 'Bundling optimizations',
        keywords: ['vite', 'webpack', 'github actions', 'ci/cd', 'eslint', 'docker', 'rollup', 'npm'],
      ),
    ],
    deliverables: [
      RoadmapDeliverable(
        id: 'fe-d1',
        level: 1,
        title: 'Semantic HTML5 & Tokenized Design Layout',
        description:
            'Build a responsive landmark-driven layout using CSS Grid, custom properties, and zero layout shift.',
        estimateLabel: 'Completed',
        xp: 100,
        prLabel: 'PR #11 Demo',
        deliverableSummary:
            'Responsive 3-breakpoint shell scoring 100 on Lighthouse SEO and Best Practices.',
        checklist: [
          'Use semantic landmarks (<header>, <nav>, <main>, <footer>)',
          'Enforce fluid typography with clamp() and logical spacing tokens',
          'Verify 0px horizontal overflow from 360px to 1440px',
        ],
      ),
      RoadmapDeliverable(
        id: 'fe-d2',
        level: 1,
        title: 'Async Data Hook with AbortController & Retry',
        description:
            'Author a reusable typed fetch hook handling race conditions, caching, and cancellation.',
        estimateLabel: 'Completed',
        xp: 120,
        prLabel: 'PR #15 Demo',
        deliverableSummary:
            'Zero-dependency typed hook preventing stale request overwrite on rapid filter switches.',
        checklist: [
          'Attach AbortController cleanup inside useEffect',
          'Expose typed loading, error, and stale-while-revalidate states',
          'Handle exponential backoff retry on transient 5xx responses',
        ],
      ),
      RoadmapDeliverable(
        id: 'fe-d3',
        level: 1,
        title: 'Strict TypeScript Utility & Schema Layer',
        description:
            'Model API responses with discriminated unions and runtime validation.',
        estimateLabel: 'Completed',
        xp: 120,
        prLabel: 'PR #18 Demo',
        deliverableSummary:
            'Eliminate all implicit any warnings with runtime-checked API contracts.',
        checklist: [
          'Enable strict, noUncheckedIndexedAccess in tsconfig.json',
          'Create discriminated union types for async request states',
          'Validate external JSON payloads at system boundaries',
        ],
      ),
      RoadmapDeliverable(
        id: 'fe-d4',
        level: 2,
        title: 'Implement Accessible Design System Components',
        description:
            'Compliant with WCAG 2.1 AA keyboard focus rings, ARIA roles & tokens.',
        estimateLabel: 'Due in 3 days',
        xp: 150,
        deliverableSummary:
            'Accessible modal, combobox, and tabs primitive tested with keyboard-only navigation.',
        checklist: [
          'Implement focus trap and Shift+Tab reverse cycling inside dialogs',
          'Restore focus to the triggering element on Escape or backdrop close',
          'Add aria-live="polite" announcements for dynamic status updates',
        ],
      ),
      RoadmapDeliverable(
        id: 'fe-d5',
        level: 2,
        title: 'Migrate State Logic to Zustand Store',
        description:
            'Engineered with persistent localStorage middleware and optimistic rollback handlers.',
        estimateLabel: 'Verified by Unit Runner',
        xp: 150,
        prLabel: 'PR #24 Demo',
        deliverableSummary:
            'Decoupled client store with selector memoization and deterministic optimistic rollbacks.',
        checklist: [
          'Split state slices and avoid broad store subscriptions',
          'Configure versioned localStorage persistence middleware',
          'Write rollback handler when optimistic mutation rejects',
        ],
      ),
      RoadmapDeliverable(
        id: 'fe-d6',
        level: 2,
        title: 'Setup Vitest & React Testing Library Suite',
        description:
            'Author end-to-end user journeys hitting minimum 85% branch coverage on interactive modals.',
        estimateLabel: 'Estimated ~4.5 hrs',
        xp: 180,
        deliverableSummary:
            'Automated CI test suite covering user-centric queries, keyboard interactions, and error states.',
        checklist: [
          'Query elements by accessible role and label rather than test IDs',
          'Test keyboard Escape, Enter, and Tab navigation flows',
          'Add Playwright smoke test for critical multi-step checkout/form flow',
        ],
      ),
      RoadmapDeliverable(
        id: 'fe-d7',
        level: 3,
        title: 'Core Web Vitals Budget & Route Code Splitting',
        description:
            'Optimize LCP below 1.8s and INP below 100ms via route-level lazy chunks and bundle analysis.',
        estimateLabel: 'Estimated ~5 hrs',
        xp: 220,
        deliverableSummary:
            'Bundle budget report reducing initial JS payload by >35% with zero CLS regressions.',
        checklist: [
          'Profile long tasks in Chrome DevTools Performance panel',
          'Split heavy chart/editor modules with React.lazy + Suspense',
          'Preload hero media and reserve explicit aspect-ratio containers',
        ],
      ),
      RoadmapDeliverable(
        id: 'fe-d8',
        level: 3,
        title: 'Micro-Frontend / Design Token Publishing Pipeline',
        description:
            'Automate semantic versioning, visual regression checks, and Storybook documentation.',
        estimateLabel: 'Estimated ~6 hrs',
        xp: 250,
        deliverableSummary:
            'CI workflow publishing typed UI primitives with automated accessibility checks.',
        checklist: [
          'Configure GitHub Actions lint, typecheck, and Vitest gates',
          'Export CSS custom property tokens alongside TypeScript types',
          'Document component keyboard contracts in interactive stories',
        ],
      ),
    ],
    prompts: [
      InterviewPrompt(
        id: 'fe-p1',
        numberLabel: 'Prompt #01',
        frequencyLabel: 'High Frequency',
        category: 'Web Vitals',
        question:
            'How do you diagnose and fix a high Interaction to Next Paint (INP) score on a data-heavy React dashboard?',
        expectedConcepts: [
          'Identify long main-thread tasks using Chrome DevTools Performance & web-vitals attribution',
          'Defer non-urgent state updates with useTransition or virtualize large lists',
          'Avoid layout thrashing by batching DOM reads/writes and memoizing expensive derived selectors',
        ],
        conceptKeywords: [
          ['long task', 'devtools', 'profiler', 'main thread', 'web-vitals', 'inp', 'attribution'],
          ['usetransition', 'deferred', 'virtual', 'windowing', 'debounce', 'chunk', 'worker'],
          ['memo', 'usememo', 'selector', 'rerender', 're-render', 'layout', 'reflow', 'thrashing'],
        ],
        sampleStructure:
            '1. Measure INP breakdown (input delay, processing duration, presentation delay) with web-vitals.\n2. Break up synchronous JS tasks (>50ms) and wrap filter/search updates in startTransition.\n3. Virtualize long tables and prevent unnecessary child re-renders.',
      ),
      InterviewPrompt(
        id: 'fe-p2',
        numberLabel: 'Prompt #02',
        frequencyLabel: 'High Frequency',
        category: 'React & State',
        question:
            'Explain Virtual DOM reconciliation and why stable keys matter during list updates.',
        expectedConcepts: [
          'Fiber tree diffing compares element types and keys level-by-level in O(n) heuristic',
          'Array index keys cause state mismatch and DOM node reuse bugs when items reorder or insert',
          'Stable unique IDs preserve component state and minimize unnecessary DOM mutations',
        ],
        conceptKeywords: [
          ['fiber', 'reconciliation', 'diff', 'tree', 'heuristic', 'virtual dom'],
          ['index', 'reorder', 'insert', 'delete', 'stale', 'bug', 'mismatch'],
          ['unique', 'stable', 'id', 'preserve', 'state', 'mutation'],
        ],
        sampleStructure:
            '1. Describe how React Fiber walks old and new trees using type + key heuristics.\n2. Contrast stable entity IDs vs array index keys during prepends/sorts.\n3. Give a concrete controlled-input bug example when index keys shift.',
      ),
      InterviewPrompt(
        id: 'fe-p3',
        numberLabel: 'Prompt #03',
        frequencyLabel: 'Medium Frequency',
        category: 'Architecture',
        question:
            'When would you choose server state caching (TanStack Query) over a global client store (Zustand/Redux)?',
        expectedConcepts: [
          'Distinguish asynchronous remote cache (staleness, invalidation, deduplication) from synchronous UI state',
          'Use query keys, staleTime, and optimistic mutations for server-owned entities',
          'Reserve Zustand/Redux for cross-route client workflows, undo/redo, or ephemeral UI coordination',
        ],
        conceptKeywords: [
          ['server state', 'cache', 'stale', 'invalidation', 'dedup', 'remote', 'async'],
          ['query key', 'staletime', 'optimistic', 'refetch', 'background', 'tanstack'],
          ['client state', 'ui state', 'zustand', 'redux', 'ephemeral', 'modal', 'workflow'],
        ],
        sampleStructure:
            '1. Separate server-owned async cache from client-owned UI state.\n2. Explain request deduplication, cache invalidation, and background revalidation.\n3. Show how both coexist cleanly without duplicating fetched payloads.',
      ),
      InterviewPrompt(
        id: 'fe-p4',
        numberLabel: 'Prompt #04',
        frequencyLabel: 'High Frequency',
        category: 'Accessibility',
        question:
            'Implement a WCAG-compliant modal keyboard trap and explain focus restoration.',
        expectedConcepts: [
          'Query focusable elements inside dialog and wrap Tab / Shift+Tab at boundaries',
          'Close on Escape key with proper aria-modal="true" and role="dialog" semantics',
          'Capture document.activeElement before open and restore focus to trigger element on unmount',
        ],
        conceptKeywords: [
          ['tab', 'shift+tab', 'focusable', 'wrap', 'trap', 'first', 'last'],
          ['escape', 'aria-modal', 'role="dialog"', 'dialog', 'aria-labelledby'],
          ['activeelement', 'restore', 'trigger', 'unmount', 'dismiss', 'return focus'],
        ],
        sampleStructure:
            '1. Set role="dialog", aria-modal="true", and aria-labelledby on the panel.\n2. Intercept Tab and Shift+Tab to loop between first and last focusable nodes.\n3. Store previous activeElement and restore focus when dismissed.',
      ),
      InterviewPrompt(
        id: 'fe-p5',
        numberLabel: 'Prompt #05',
        frequencyLabel: 'High Frequency',
        category: 'Accessibility',
        question:
            'How would you structure a multi-step form in React with client-side validation, accessibility focus management, and persistent draft storage?',
        expectedConcepts: [
          'Aria-live announcements & focus management across route steps',
          'Decoupled schema validation (Zod/Yup) per sub-step state',
          'Form state isolation with persistent local storage recovery',
        ],
        conceptKeywords: [
          ['aria-live', 'focus', 'heading', 'step', 'announc', 'accessibility', 'a11y'],
          ['zod', 'yup', 'schema', 'validation', 'per-step', 'sub-step', 'error'],
          ['localstorage', 'persist', 'draft', 'recovery', 'debounce', 'state', 'reducer'],
        ],
        sampleStructure:
            '1. Model step transitions with a state machine or reducer plus per-step Zod schemas.\n2. Move focus to the new step heading and announce validation errors via aria-live.\n3. Debounce draft serialization to localStorage with a schema version key.',
      ),
    ],
    sampleResumeText: '''Jordan Lee — Frontend Developer
Skills: JavaScript (ES6+), React 19, TypeScript, Tailwind CSS, HTML5, CSS Grid, Flexbox, Vite, GitHub Actions, REST APIs, Zustand.
Experience:
- Built responsive customer analytics dashboard in React + TypeScript with reusable hooks and Tailwind design tokens.
- Reduced build bundle time by 40% migrating legacy Webpack config to Vite and CI pipelines.
- Implemented client-side filtering and optimistic updates using Zustand store.''',
    sampleJobDescription: '''Senior-Track Frontend Developer
Requirements:
- Strong mastery of JavaScript (ES6+, async/await) and React architecture with custom hooks.
- Production experience with TypeScript generics, strict typing, and schema validation (Zod).
- State management expertise (Redux Toolkit or Zustand) and TanStack Query.
- Deep commitment to Web Accessibility (WCAG 2.1 AA, ARIA roles, keyboard navigation).
- Automated testing with Jest, Vitest, React Testing Library, and Playwright E2E.
- Proven optimization of Core Web Vitals (LCP, INP, CLS) and code splitting.''',
  ),
  RoleTrack(
    id: RoleId.backendDeveloper,
    name: 'Backend Developer',
    shortLabel: 'Backend',
    benchmarkSummary:
        'Backend engineering benchmarks evaluate API design, relational data modeling, concurrency, distributed caching, observability, and security.',
    jobCountLabel: 'Calibrated against 118 backend platform engineering specs.',
    weeklyInsight:
        'Backend candidates who explain idempotency keys and database indexing trade-offs score 38% higher in system rounds.',
    competencies: [
      Competency(id: 'be-node', name: 'Node.js / Go / Python', category: 'Core Runtime', currentScore: 84, targetScore: 85, summary: 'Concurrency, streams, event loop', keywords: ['node', 'typescript', 'go', 'python', 'express', 'fastapi', 'async']),
      Competency(id: 'be-sql', name: 'PostgreSQL & Indexing', category: 'Data Persistence', currentScore: 76, targetScore: 85, summary: 'B-Tree indexes, query plans, ACID', keywords: ['postgres', 'postgresql', 'sql', 'index', 'transactions', 'acid', 'explain']),
      Competency(id: 'be-api', name: 'REST & API Contracts', category: 'API Design', currentScore: 88, targetScore: 85, summary: 'Pagination, idempotency, OpenAPI', keywords: ['rest', 'api', 'openapi', 'idempotency', 'pagination', 'grpc', 'graphql']),
      Competency(id: 'be-auth', name: 'Auth & Security', category: 'Identity & Access', currentScore: 68, targetScore: 80, summary: 'OAuth2, JWT rotation, rate limiting', keywords: ['oauth', 'jwt', 'rbac', 'rate limit', 'security', 'csrf', 'cors']),
      Competency(id: 'be-cache', name: 'Redis & Caching', category: 'Performance', currentScore: 58, targetScore: 80, summary: 'TTL eviction, cache-aside patterns', keywords: ['redis', 'cache', 'ttl', 'invalidation', 'memcached']),
      Competency(id: 'be-queue', name: 'Queues & Async Jobs', category: 'Distributed Systems', currentScore: 48, targetScore: 75, summary: 'BullMQ, Kafka, dead-letter queues', keywords: ['kafka', 'rabbitmq', 'queue', 'worker', 'bullmq', 'dlq', 'webhook']),
      Competency(id: 'be-obs', name: 'Observability & Logs', category: 'Reliability', currentScore: 52, targetScore: 75, summary: 'OpenTelemetry, structured logging', keywords: ['opentelemetry', 'prometheus', 'grafana', 'logging', 'metrics', 'tracing']),
      Competency(id: 'be-test', name: 'Integration Testing', category: 'Quality', currentScore: 64, targetScore: 75, summary: 'Testcontainers, contract mocks', keywords: ['integration test', 'supertest', 'testcontainers', 'pytest', 'vitest']),
      Competency(id: 'be-docker', name: 'Docker & CI/CD', category: 'Infrastructure', currentScore: 79, targetScore: 75, summary: 'Multi-stage builds, health checks', keywords: ['docker', 'kubernetes', 'ci/cd', 'github actions', 'terraform']),
    ],
    deliverables: [
      RoadmapDeliverable(
        id: 'be-d1',
        level: 1,
        title: 'Normalized Schema & Migration Pipeline',
        description: 'Design Postgres tables with foreign keys, composite indexes, and rollback migrations.',
        estimateLabel: 'Completed',
        xp: 100,
        prLabel: 'PR #09 Demo',
        deliverableSummary: 'Zero-downtime migration suite with EXPLAIN ANALYZE verification.',
        checklist: ['Add composite index on high-cardinality filter columns', 'Enforce foreign-key constraints and check constraints', 'Verify query plans under 100k seeded rows'],
      ),
      RoadmapDeliverable(
        id: 'be-d2',
        level: 1,
        title: 'Idempotent Webhook & Payment Handler',
        description: 'Guarantee exactly-once side effects using idempotency keys and database transactions.',
        estimateLabel: 'Completed',
        xp: 130,
        prLabel: 'PR #14 Demo',
        deliverableSummary: 'Atomic webhook processor resistant to duplicate retries.',
        checklist: ['Store idempotency key with unique index', 'Wrap ledger mutation + status update in single transaction', 'Return cached 200 payload on replay'],
      ),
      RoadmapDeliverable(
        id: 'be-d3',
        level: 2,
        title: 'Sliding-Window Rate Limiter in Redis',
        description: 'Protect public endpoints with atomic Lua scripts and standard Retry-After headers.',
        estimateLabel: 'Due in 4 days',
        xp: 160,
        deliverableSummary: 'Sub-2ms distributed rate limiter with graceful fallback.',
        checklist: ['Use atomic Redis INCR/ZSET window', 'Emit X-RateLimit-Remaining and Retry-After headers', 'Add integration test verifying 429 burst behavior'],
      ),
      RoadmapDeliverable(
        id: 'be-d4',
        level: 2,
        title: 'Async Job Worker with Dead-Letter Queue',
        description: 'Offload email/PDF generation to background workers with exponential backoff.',
        estimateLabel: 'Estimated ~4 hrs',
        xp: 160,
        deliverableSummary: 'Resilient worker pool isolating transient failures.',
        checklist: ['Configure max retry attempts and jittered backoff', 'Route poisoned payloads to DLQ for inspection', 'Expose /healthz readiness probe'],
      ),
      RoadmapDeliverable(
        id: 'be-d5',
        level: 3,
        title: 'OpenTelemetry Tracing Across API + DB',
        description: 'Instrument request spans from HTTP ingress through SQL queries.',
        estimateLabel: 'Estimated ~5 hrs',
        xp: 220,
        deliverableSummary: 'End-to-end trace correlation IDs in structured JSON logs.',
        checklist: ['Propagate traceparent header across services', 'Redact PII from structured log payloads', 'Alert on p95 latency regression'],
      ),
    ],
    prompts: [
      InterviewPrompt(
        id: 'be-p1',
        numberLabel: 'Prompt #01',
        frequencyLabel: 'High Frequency',
        category: 'Databases',
        question: 'How do you diagnose and fix an N+1 query bottleneck in a relational API endpoint?',
        expectedConcepts: ['Detect repeated queries via query logs or OpenTelemetry spans', 'Replace per-row queries with JOINs, WHERE IN batching, or DataLoader', 'Verify reduced query count and latency with EXPLAIN ANALYZE'],
        conceptKeywords: [['n+1', 'log', 'span', 'trace', 'profiler'], ['join', 'batch', 'dataloader', 'where in', 'eager'], ['explain', 'latency', 'query count', 'index']],
        sampleStructure: '1. Confirm N+1 via SQL query logging.\n2. Batch child lookups with WHERE IN or eager JOIN.\n3. Add covering index and validate with EXPLAIN ANALYZE.',
      ),
      InterviewPrompt(
        id: 'be-p2',
        numberLabel: 'Prompt #02',
        frequencyLabel: 'High Frequency',
        category: 'Distributed Systems',
        question: 'Explain how you design an idempotent POST endpoint for financial or order mutations.',
        expectedConcepts: ['Require client-generated Idempotency-Key header stored with request hash', 'Execute mutation inside atomic DB transaction with unique key constraint', 'Replay stored response on duplicate key and reject mismatched payloads'],
        conceptKeywords: [['idempotency', 'header', 'uuid', 'hash'], ['transaction', 'atomic', 'unique', 'lock'], ['replay', 'duplicate', '409', 'mismatch']],
        sampleStructure: '1. Accept Idempotency-Key header.\n2. Guard with unique constraint inside DB transaction.\n3. Return cached response on safe retries.',
      ),
      InterviewPrompt(
        id: 'be-p3',
        numberLabel: 'Prompt #03',
        frequencyLabel: 'High Frequency',
        category: 'Caching',
        question: 'How do you prevent cache stampedes when a hot Redis key expires under high traffic?',
        expectedConcepts: ['Explain thundering herd / simultaneous origin DB misses', 'Use single-flight mutex locks or probabilistic early expiration', 'Serve stale-while-revalidate fallback during background refresh'],
        conceptKeywords: [['stampede', 'thundering herd', 'miss', 'origin'], ['mutex', 'lock', 'singleflight', 'early', 'jitter'], ['stale', 'fallback', 'background', 'ttl']],
        sampleStructure: '1. Explain simultaneous origin overload on TTL expiry.\n2. Apply request coalescing / distributed lock.\n3. Add TTL jitter and stale fallback.',
      ),
      InterviewPrompt(
        id: 'be-p4',
        numberLabel: 'Prompt #04',
        frequencyLabel: 'Medium Frequency',
        category: 'Security',
        question: 'Compare short-lived JWT access tokens + refresh rotation vs opaque server sessions.',
        expectedConcepts: ['Stateless verification vs immediate revocation trade-offs', 'Refresh token rotation and reuse detection to limit theft blast radius', 'HttpOnly Secure SameSite cookie storage against XSS'],
        conceptKeywords: [['stateless', 'revocation', 'session', 'trade-off'], ['rotation', 'refresh', 'reuse', 'revoke'], ['httponly', 'cookie', 'xss', 'csrf', 'samesite']],
        sampleStructure: '1. Contrast verification latency vs revocation control.\n2. Detail refresh token family rotation.\n3. Specify HttpOnly cookie hardening.',
      ),
      InterviewPrompt(
        id: 'be-p5',
        numberLabel: 'Prompt #05',
        frequencyLabel: 'High Frequency',
        category: 'Reliability',
        question: 'How would you handle backpressure and retries for a downstream third-party webhook integration?',
        expectedConcepts: ['Decouple ingress from delivery using persistent queue', 'Apply exponential backoff with jitter and circuit breaker', 'Isolate permanently failing messages into a dead-letter queue'],
        conceptKeywords: [['queue', 'async', 'buffer', 'backpressure'], ['backoff', 'jitter', 'circuit breaker', 'timeout'], ['dead-letter', 'dlq', 'alert', 'replay']],
        sampleStructure: '1. Enqueue outbound events immediately.\n2. Rate-limit workers and apply circuit breaking.\n3. Route exhausted retries to DLQ.',
      ),
    ],
    sampleResumeText: '''Alex Rivera — Backend Developer
Skills: Node.js, TypeScript, Express, PostgreSQL, SQL indexing, REST APIs, Docker, GitHub Actions, JWT authentication.
Experience:
- Designed RESTful APIs in Node.js + PostgreSQL serving 15k daily requests with OpenAPI documentation.
- Containerized microservices using multi-stage Dockerfiles and automated CI test pipelines.''',
    sampleJobDescription: '''Backend Engineer (Platform)
Requirements:
- Node.js/TypeScript or Go backend architecture, REST & idempotent API design.
- Deep PostgreSQL query optimization, indexing, and ACID transactions.
- Distributed caching with Redis, async job queues (BullMQ/Kafka), and dead-letter handling.
- Observability with OpenTelemetry, structured logs, and integration testing.''',
  ),
  RoleTrack(
    id: RoleId.fullStackDeveloper,
    name: 'Full Stack Developer',
    shortLabel: 'Full Stack',
    benchmarkSummary:
        'Full stack roles demand end-to-end ownership across React/TypeScript UI, typed backend APIs, database schemas, authentication, and deployment.',
    jobCountLabel: 'Calibrated against 134 product-engineering job specs.',
    weeklyInsight:
        'Full stack portfolios with shared end-to-end TypeScript validation (client to DB) get 2.1x more technical callbacks.',
    competencies: [
      Competency(id: 'fs-react', name: 'React & Next.js / Vite', category: 'Frontend Architecture', currentScore: 80, targetScore: 85, summary: 'SSR/SPA routing, form UX', keywords: ['react', 'next', 'vite', 'frontend', 'components']),
      Competency(id: 'fs-ts', name: 'End-to-End TypeScript', category: 'Type Safety', currentScore: 76, targetScore: 85, summary: 'Shared DTOs & Zod schemas', keywords: ['typescript', 'zod', 'trpc', 'types', 'schema']),
      Competency(id: 'fs-api', name: 'Node / Express APIs', category: 'Backend Services', currentScore: 78, targetScore: 80, summary: 'Validation, middleware, REST', keywords: ['node', 'express', 'api', 'rest', 'middleware']),
      Competency(id: 'fs-db', name: 'SQL & ORM Modeling', category: 'Databases', currentScore: 68, targetScore: 80, summary: 'Postgres, Drizzle/Prisma', keywords: ['postgres', 'sql', 'prisma', 'drizzle', 'database', 'migrations']),
      Competency(id: 'fs-auth', name: 'Auth & Session Flows', category: 'Security', currentScore: 62, targetScore: 80, summary: 'OAuth2, RBAC, secure cookies', keywords: ['auth', 'oauth', 'session', 'rbac', 'jwt', 'security']),
      Competency(id: 'fs-state', name: 'Data Fetching & Caching', category: 'Client Sync', currentScore: 66, targetScore: 75, summary: 'Optimistic UI & pagination', keywords: ['tanstack', 'query', 'cache', 'optimistic', 'pagination']),
      Competency(id: 'fs-test', name: 'E2E & API Testing', category: 'Quality', currentScore: 46, targetScore: 75, summary: 'Playwright & Supertest', keywords: ['playwright', 'vitest', 'jest', 'testing', 'e2e']),
      Competency(id: 'fs-cloud', name: 'CI/CD & Cloud Deploy', category: 'DevOps', currentScore: 72, targetScore: 75, summary: 'Docker, env secrets, Cloud Run', keywords: ['docker', 'ci/cd', 'deploy', 'cloud', 'github actions']),
      Competency(id: 'fs-a11y', name: 'UI Polish & WCAG', category: 'Product Craft', currentScore: 54, targetScore: 75, summary: 'Responsive states & a11y', keywords: ['accessibility', 'wcag', 'responsive', 'css', 'tailwind']),
    ],
    deliverables: [
      RoadmapDeliverable(id: 'fs-d1', level: 1, title: 'Shared Zod Contract Across Client & Server', description: 'Validate form input on client and reuse exact schema in Express middleware.', estimateLabel: 'Completed', xp: 110, prLabel: 'PR #08 Demo', deliverableSummary: 'Single source of truth eliminating client/API payload drift.', checklist: ['Export shared schema from /shared directory', 'Return field-level 400 validation errors', 'Render inline accessible error summaries']),
      RoadmapDeliverable(id: 'fs-d2', level: 2, title: 'Role-Based Auth & Protected API Middleware', description: 'Implement session cookies, RBAC route guards, and server-side ownership checks.', estimateLabel: 'Due in 2 days', xp: 160, deliverableSummary: 'Zero trust backend enforcing ownership on every mutation.', checklist: ['Verify session token server-side on protected routes', 'Prevent IDOR by scoping queries to authenticated userId', 'Write negative authorization tests for 401/403']),
      RoadmapDeliverable(id: 'fs-d3', level: 2, title: 'Full-Stack Playwright Checkout / CRUD Suite', description: 'Test real UI flows against seeded test database in CI.', estimateLabel: 'Estimated ~4 hrs', xp: 170, deliverableSummary: 'Automated happy-path and validation-error E2E coverage.', checklist: ['Seed isolated test DB before suite', 'Verify optimistic UI rollback on server 500', 'Run headless in GitHub Actions']),
      RoadmapDeliverable(id: 'fs-d4', level: 3, title: 'Production Observability & Zero-Downtime Deploy', description: 'Add structured request logging, health checks, and rolling container deploys.', estimateLabel: 'Estimated ~5 hrs', xp: 220, deliverableSummary: 'Production-hardened Cloud Run / container pipeline.', checklist: ['Expose /api/health verifying DB connectivity', 'Sanitize error stacks in production responses', 'Automate build + migration step in CI']),
    ],
    prompts: [
      InterviewPrompt(id: 'fs-p1', numberLabel: 'Prompt #01', frequencyLabel: 'High Frequency', category: 'Architecture', question: 'Walk through how you prevent Insecure Direct Object Reference (IDOR) vulnerabilities in a full-stack app.', expectedConcepts: ['Derive actor identity strictly from verified server session, never client body', 'Scope database WHERE clauses with both resource ID and owner/tenant ID', 'Add automated negative tests asserting 403/404 for cross-user access'], conceptKeywords: [['session', 'token', 'server', 'never trust', 'client'], ['where', 'owner', 'tenant', 'scope', 'query'], ['403', '404', 'test', 'cross-user', 'unauthorized']], sampleStructure: '1. Extract userId only from verified session/JWT.\n2. Enforce ownership predicate directly in DB query.\n3. Test cross-tenant access attempts.'),
      InterviewPrompt(id: 'fs-p2', numberLabel: 'Prompt #02', frequencyLabel: 'High Frequency', category: 'Type Safety', question: 'How do you keep database schemas, backend API responses, and React UI types synchronized?', expectedConcepts: ['Single source of truth via Drizzle/Prisma + Zod schemas', 'Validate external boundaries at runtime rather than trusting compile-time casts', 'Surface typed API errors cleanly to UI form states'], conceptKeywords: [['single source', 'prisma', 'drizzle', 'zod', 'shared'], ['runtime', 'boundary', 'parse', 'validate'], ['error', 'form', 'ui', 'infer']], sampleStructure: '1. Define schema once with Drizzle/Zod.\n2. Infer TypeScript types for API & client.\n3. Validate boundaries at runtime.'),
      InterviewPrompt(id: 'fs-p3', numberLabel: 'Prompt #03', frequencyLabel: 'Medium Frequency', category: 'Performance', question: 'How do you optimize a slow full-stack search page hitting a 500k-row Postgres table?', expectedConcepts: ['Debounce client input and cancel stale requests with AbortController', 'Use cursor pagination and trigram/GIN full-text index in Postgres', 'Cache frequent hot queries and avoid SELECT * over-fetching'], conceptKeywords: [['debounce', 'abort', 'cancel', 'client'], ['cursor', 'gin', 'trigram', 'full-text', 'index', 'limit'], ['cache', 'select', 'projection', 'payload']], sampleStructure: '1. Debounce + abort stale fetches on client.\n2. Replace OFFSET with cursor pagination + GIN index.\n3. Project only needed columns.'),
      InterviewPrompt(id: 'fs-p4', numberLabel: 'Prompt #04', frequencyLabel: 'High Frequency', category: 'State & UX', question: 'Design an optimistic UI update flow for reordering tasks with safe failure rollback.', expectedConcepts: ['Snapshot previous state before mutating local UI immediately', 'Send idempotent mutation request to backend API', 'Rollback to snapshot and notify user via accessible toast on error'], conceptKeywords: [['snapshot', 'previous', 'immediate', 'optimistic'], ['idempotent', 'mutation', 'api', 'persist'], ['rollback', 'revert', 'error', 'toast', 'retry']], sampleStructure: '1. Snapshot prior order and update UI optimistically.\n2. Dispatch PATCH order request.\n3. Restore snapshot and show retry banner on failure.'),
      InterviewPrompt(id: 'fs-p5', numberLabel: 'Prompt #05', frequencyLabel: 'Medium Frequency', category: 'Deployment', question: 'How do you handle database schema migrations safely during zero-downtime deployments?', expectedConcepts: ['Use expand-and-contract pattern across two releases', 'Avoid destructive column drops or long table locks during traffic', 'Run backward-compatible migrations before rolling new app containers'], conceptKeywords: [['expand', 'contract', 'two', 'backward'], ['lock', 'drop', 'nullable', 'destructive'], ['rolling', 'migration', 'before', 'container']], sampleStructure: '1. Add new nullable column first (expand).\n2. Dual-write and backfill while old code runs.\n3. Cut over reads and drop legacy column later (contract).'),
    ],
    sampleResumeText: '''Samira Patel — Full Stack Developer
Skills: React, TypeScript, Node.js, Express, PostgreSQL, Prisma, Tailwind CSS, Docker, GitHub Actions.
Experience:
- Built end-to-end SaaS booking portal with React frontend, Express REST API, and Postgres database.
- Implemented OAuth login and role-based access control for admin and member workspaces.''',
    sampleJobDescription: '''Full Stack Engineer
Requirements:
- React + TypeScript frontend craftsmanship and accessible UI design.
- Node.js/Express APIs with PostgreSQL + Drizzle/Prisma schema design.
- Shared Zod validation, secure session auth, Playwright E2E testing, and Docker CI/CD.''',
  ),
  RoleTrack(
    id: RoleId.softwareEngineer,
    name: 'Software Engineer',
    shortLabel: 'SWE',
    benchmarkSummary:
        'Generalist Software Engineer tracks emphasize data structures & algorithms, clean modular design, concurrency, testing rigor, and system scalability.',
    jobCountLabel: 'Calibrated against 165 Tier-1 SWE new-grad & mid-level rubrics.',
    weeklyInsight:
        'Candidates who state time/space complexity before coding pass algorithmic screens 35% more consistently.',
    competencies: [
      Competency(id: 'swe-dsa', name: 'Data Structures & Algos', category: 'Problem Solving', currentScore: 76, targetScore: 85, summary: 'Graphs, DP, complexity analysis', keywords: ['algorithms', 'data structures', 'trees', 'graphs', 'complexity', 'leetcode', 'dynamic programming']),
      Competency(id: 'swe-sys', name: 'System Design', category: 'Architecture', currentScore: 62, targetScore: 80, summary: 'Load balancing, sharding, CAP', keywords: ['system design', 'sharding', 'load balancer', 'scalability', 'caching', 'microservices']),
      Competency(id: 'swe-oop', name: 'Clean Code & Design', category: 'Engineering Craft', currentScore: 84, targetScore: 85, summary: 'Modularity, SOLID, refactoring', keywords: ['oop', 'solid', 'design patterns', 'refactoring', 'typescript', 'java', 'python']),
      Competency(id: 'swe-conc', name: 'Concurrency & Threads', category: 'Systems', currentScore: 54, targetScore: 75, summary: 'Locks, deadlocks, async pools', keywords: ['concurrency', 'multithreading', 'mutex', 'async', 'race condition', 'deadlock']),
      Competency(id: 'swe-db', name: 'Storage & Databases', category: 'Persistence', currentScore: 72, targetScore: 80, summary: 'SQL vs NoSQL, indexing', keywords: ['sql', 'nosql', 'postgres', 'mongodb', 'index', 'transactions']),
      Competency(id: 'swe-test', name: 'Testing & Debugging', category: 'Quality', currentScore: 68, targetScore: 80, summary: 'Unit, property, bisecting bugs', keywords: ['unit test', 'debugging', 'tdd', 'mocking', 'integration test']),
      Competency(id: 'swe-git', name: 'Git & Code Review', category: 'Collaboration', currentScore: 88, targetScore: 80, summary: 'Atomic PRs, bisect, rebasing', keywords: ['git', 'code review', 'pull request', 'ci/cd']),
      Competency(id: 'swe-net', name: 'Networking & HTTP', category: 'Foundations', currentScore: 70, targetScore: 75, summary: 'TLS, DNS, TCP, HTTP/2', keywords: ['http', 'tcp', 'dns', 'tls', 'grpc', 'websockets']),
      Competency(id: 'swe-sec', name: 'Defensive Coding', category: 'Reliability', currentScore: 48, targetScore: 75, summary: 'Input sanitization, bounds', keywords: ['validation', 'sanitization', 'security', 'error handling', 'resilience']),
    ],
    deliverables: [
      RoadmapDeliverable(id: 'swe-d1', level: 1, title: 'LRU Cache & Rate Limiter Library', description: 'Implement O(1) LRU cache with doubly-linked list + hash map and thread-safe tests.', estimateLabel: 'Completed', xp: 110, prLabel: 'PR #06 Demo', deliverableSummary: 'Benchmarked O(1) get/put operations with 100% edge-case coverage.', checklist: ['Handle capacity 0 and duplicate key updates', 'Write deterministic TTL expiration tests', 'Benchmark 100k operations under 50ms']),
      RoadmapDeliverable(id: 'swe-d2', level: 2, title: 'Distributed URL Shortener System Design Doc', description: 'Author RFC covering read/write ratio, Base62 collision avoidance, and caching.', estimateLabel: 'Due in 5 days', xp: 160, deliverableSummary: 'Complete architecture RFC with capacity math and failure modes.', checklist: ['Estimate QPS and 5-year storage footprint', 'Compare counter vs hash collision strategies', 'Design read-through Redis cache tier']),
      RoadmapDeliverable(id: 'swe-d3', level: 3, title: 'Concurrent Worker Pool with Graceful Shutdown', description: 'Build bounded task queue draining in-flight work cleanly on SIGTERM.', estimateLabel: 'Estimated ~5 hrs', xp: 210, deliverableSummary: 'Zero dropped jobs under simulated process termination.', checklist: ['Bound max concurrency with semaphore', 'Implement timeout cancellation per job', 'Drain active promises on SIGTERM']),
    ],
    prompts: [
      InterviewPrompt(id: 'swe-p1', numberLabel: 'Prompt #01', frequencyLabel: 'High Frequency', category: 'Algorithms', question: 'How do you design an LRU Cache supporting O(1) get and put operations?', expectedConcepts: ['Combine HashMap for O(1) lookup with Doubly Linked List for O(1) eviction order', 'Move accessed nodes to head and evict tail on capacity overflow', 'Handle edge cases: existing key update, capacity=1, and thread safety'], conceptKeywords: [['hashmap', 'map', 'doubly linked list', 'o(1)'], ['head', 'tail', 'evict', 'move', 'capacity'], ['edge case', 'update', 'capacity', 'lock', 'concurrent']], sampleStructure: '1. HashMap + Doubly Linked List structure.\n2. Detach & promote node on get/put.\n3. Evict tail node when full.'),
      InterviewPrompt(id: 'swe-p2', numberLabel: 'Prompt #02', frequencyLabel: 'High Frequency', category: 'System Design', question: 'Design a scalable notification service supporting email, push, and SMS with rate limits.', expectedConcepts: ['Separate ingestion API from channel-specific worker queues', 'Respect per-user preferences, deduplication, and provider rate limits', 'Ensure retry with exponential backoff and dead-letter monitoring'], conceptKeywords: [['queue', 'worker', 'async', 'channel', 'fanout'], ['preference', 'dedup', 'rate limit', 'template'], ['retry', 'backoff', 'dlq', 'monitoring', 'metrics']], sampleStructure: '1. Ingestion API validates & stores event.\n2. Router checks preferences and fans out to channel queues.\n3. Workers enforce rate limits and handle retries.'),
      InterviewPrompt(id: 'swe-p3', numberLabel: 'Prompt #03', frequencyLabel: 'Medium Frequency', category: 'Concurrency', question: 'What causes a race condition vs a deadlock, and how do you prevent both?', expectedConcepts: ['Race condition arises from unsynchronized shared state mutation order', 'Deadlock occurs via circular lock acquisition (Coffman conditions)', 'Prevent via immutability, lock ordering, timeouts, or message passing'], conceptKeywords: [['race', 'shared state', 'unsynchronized', 'order'], ['deadlock', 'circular', 'lock', 'hold and wait'], ['immutable', 'lock ordering', 'timeout', 'mutex', 'channel']], sampleStructure: '1. Define race condition vs deadlock.\n2. Explain circular lock wait.\n3. Mitigate with consistent lock ordering and immutable state.'),
      InterviewPrompt(id: 'swe-p4', numberLabel: 'Prompt #04', frequencyLabel: 'High Frequency', category: 'Engineering Craft', question: 'How do you safely refactor a tightly coupled legacy module without breaking production?', expectedConcepts: ['Wrap existing behavior in characterization/golden tests first', 'Introduce seam/interface behind feature flag or branch-by-abstraction', 'Shift traffic incrementally and remove legacy path after verification'], conceptKeywords: [['characterization', 'test', 'baseline', 'coverage'], ['interface', 'seam', 'feature flag', 'strangler', 'abstraction'], ['incremental', 'shadow', 'verify', 'remove']], sampleStructure: '1. Lock current behavior with characterization tests.\n2. Extract interface and build new implementation behind flag.\n3. Validate parity before retiring old code.'),
      InterviewPrompt(id: 'swe-p5', numberLabel: 'Prompt #05', frequencyLabel: 'Medium Frequency', category: 'Networking', question: 'Explain what happens end-to-end when a client sends an HTTPS request to an API server.', expectedConcepts: ['DNS resolution, TCP 3-way handshake, and TLS certificate/key exchange', 'Load balancer termination, HTTP routing, and middleware execution', 'Response serialization, keep-alive reuse, and status semantics'], conceptKeywords: [['dns', 'tcp', 'handshake', 'tls', 'ssl', 'certificate'], ['load balancer', 'reverse proxy', 'route', 'middleware'], ['response', 'keep-alive', 'status', 'serialize']], sampleStructure: '1. DNS -> TCP -> TLS handshake.\n2. Reverse proxy / load balancer routing.\n3. App handler, DB read, and keep-alive response.'),
    ],
    sampleResumeText: '''Taylor Chen — Software Engineer
Skills: Python, TypeScript, Java, Data Structures & Algorithms, SQL, Git, Docker, Unit Testing, REST APIs.
Experience:
- Built internal workflow automation tools reducing manual QA triage by 30%.
- Maintained 85%+ unit test coverage across core billing calculation modules.''',
    sampleJobDescription: '''Software Engineer
Requirements:
- Strong foundation in Data Structures, Algorithms, and complexity trade-offs.
- Experience designing scalable systems, concurrency-safe services, and SQL/NoSQL storage.
- Clean modular code, automated testing, and networking fundamentals.''',
  ),
  RoleTrack(
    id: RoleId.uiUxDesigner,
    name: 'UI/UX Designer',
    shortLabel: 'UI/UX',
    benchmarkSummary:
        'UI/UX benchmarks measure user research synthesis, interaction flows, Figma component systems, accessibility contrast, and usability testing.',
    jobCountLabel: 'Calibrated against 96 product design & UX team rubrics.',
    weeklyInsight:
        'Designers presenting measurable usability test findings (task completion & error drop) advance 2.4x faster.',
    competencies: [
      Competency(id: 'ux-sys', name: 'Figma Design Systems', category: 'Visual Systems', currentScore: 86, targetScore: 85, summary: 'Variables, variants, auto-layout', keywords: ['figma', 'design system', 'tokens', 'variables', 'auto-layout', 'components']),
      Competency(id: 'ux-ia', name: 'User Flows & IA', category: 'Interaction Design', currentScore: 80, targetScore: 85, summary: 'Edge cases, empty/error states', keywords: ['user flow', 'information architecture', 'wireframe', 'edge cases', 'prototype']),
      Competency(id: 'ux-res', name: 'User Research & Synthesis', category: 'Discovery', currentScore: 66, targetScore: 80, summary: 'Contextual inquiry, affinity maps', keywords: ['user research', 'interviews', 'affinity', 'personas', 'jtbd', 'discovery']),
      Competency(id: 'ux-test', name: 'Usability Testing', category: 'Validation', currentScore: 56, targetScore: 80, summary: 'Moderated tasks, SUS, heuristic audit', keywords: ['usability testing', 'heuristic', 'moderation', 'task completion', 'a/b test']),
      Competency(id: 'ux-a11y', name: 'Accessibility & Contrast', category: 'Inclusive Design', currentScore: 52, targetScore: 80, summary: 'WCAG AA contrast, focus order', keywords: ['accessibility', 'wcag', 'contrast', 'color blind', 'focus order', 'screen reader']),
      Competency(id: 'ux-type', name: 'Typography & Hierarchy', category: 'Visual Craft', currentScore: 84, targetScore: 85, summary: 'Modular scales, scannability', keywords: ['typography', 'hierarchy', 'spacing', 'grid', 'visual design']),
      Competency(id: 'ux-proto', name: 'Interactive Prototyping', category: 'Motion & Micro-UX', currentScore: 74, targetScore: 75, summary: 'Smart animate, state transitions', keywords: ['prototype', 'micro-interaction', 'motion', 'figma prototype']),
      Competency(id: 'ux-handoff', name: 'Eng Handoff & Specs', category: 'Collaboration', currentScore: 70, targetScore: 75, summary: 'Dev Mode tokens, responsive specs', keywords: ['handoff', 'dev mode', 'css', 'tokens', 'developers']),
      Competency(id: 'ux-copy', name: 'UX Microcopy', category: 'Content Design', currentScore: 60, targetScore: 75, summary: 'Actionable errors & empty states', keywords: ['microcopy', 'ux writing', 'empty state', 'error message']),
    ],
    deliverables: [
      RoadmapDeliverable(id: 'ux-d1', level: 1, title: 'Tokenized Multi-Theme Figma Component Library', description: 'Build semantic light/dark color variables, spacing scale, and interactive button states.', estimateLabel: 'Completed', xp: 110, prLabel: 'Figma Kit v2', deliverableSummary: 'Accessible token kit passing WCAG AA contrast across both themes.', checklist: ['Bind semantic surface/text variables', 'Include hover, focus-visible, disabled, loading variants', 'Verify 4.5:1 text contrast']),
      RoadmapDeliverable(id: 'ux-d2', level: 2, title: 'Moderated Usability Study & Findings Deck', description: 'Run 5 task-based sessions, log friction severity, and ship redesigned flow.', estimateLabel: 'Due in 3 days', xp: 160, deliverableSummary: 'Before/after prototype lifting task success rate from 64% to 92%.', checklist: ['Write unbiased task script without leading language', 'Tag timestamps of hesitation or mis-clicks', 'Prioritize fixes by frequency × severity']),
      RoadmapDeliverable(id: 'ux-d3', level: 3, title: 'End-to-End Accessibility Annotation Spec', description: 'Annotate heading order, ARIA landmarks, and keyboard tab sequence for engineering.', estimateLabel: 'Estimated ~4 hrs', xp: 200, deliverableSummary: 'Zero-ambiguity handoff spec reducing frontend QA cycles.', checklist: ['Map H1-H4 semantic hierarchy', 'Specify focus return target on modal close', 'Document reduced-motion fallback']),
    ],
    prompts: [
      InterviewPrompt(id: 'ux-p1', numberLabel: 'Prompt #01', frequencyLabel: 'High Frequency', category: 'Design Systems', question: 'How do you structure semantic design tokens to support both light and dark modes without contrast bugs?', expectedConcepts: ['Separate primitive palette tokens from semantic role tokens (surface, on-surface)', 'Test WCAG AA contrast ratios (4.5:1 body, 3:1 UI) in both modes', 'Document token naming conventions for Figma Variables and CSS alignment'], conceptKeywords: [['primitive', 'semantic', 'role', 'token', 'variable'], ['contrast', 'wcag', '4.5', 'dark mode', 'light mode'], ['naming', 'css', 'handoff', 'system']], sampleStructure: '1. Two-tier tokens: primitives -> semantic roles.\n2. Audit contrast pairs independently per theme.\n3. Sync token names with engineering CSS vars.'),
      InterviewPrompt(id: 'ux-p2', numberLabel: 'Prompt #02', frequencyLabel: 'High Frequency', category: 'Research', question: 'How do you run an unbiased usability test on an early interactive prototype?', expectedConcepts: ['Define realistic scenario-based tasks without naming UI labels', 'Observe silently, ask open-ended follow-ups, and measure task completion/errors', 'Synthesize patterns across 5+ participants before jumping to solutions'], conceptKeywords: [['scenario', 'task', 'unbiased', 'leading'], ['observe', 'completion', 'error', 'think aloud', 'metrics'], ['synthesize', 'pattern', 'severity', 'iteration']], sampleStructure: '1. Frame goal-based scenarios.\n2. Avoid leading questions during think-aloud.\n3. Quantify task success & prioritize severity.'),
      InterviewPrompt(id: 'ux-p3', numberLabel: 'Prompt #03', frequencyLabel: 'Medium Frequency', category: 'Interaction', question: 'What edge states do designers commonly forget in complex SaaS tables or forms?', expectedConcepts: ['Empty state with clear first action, skeleton loading, and partial error recovery', 'Long/truncated strings, zero-results filter state, and offline/retry feedback', 'Keyboard focus preservation when rows update or delete'], conceptKeywords: [['empty', 'loading', 'skeleton', 'error'], ['truncat', 'overflow', 'zero', 'filter', 'retry'], ['keyboard', 'focus', 'delete', 'accessibility']], sampleStructure: '1. Loading, empty, partial-error, and offline states.\n2. Text truncation & responsive overflow rules.\n3. Focus management after destructive actions.'),
      InterviewPrompt(id: 'ux-p4', numberLabel: 'Prompt #04', frequencyLabel: 'High Frequency', category: 'Accessibility', question: 'How do you design status indicators so color-blind users never miss critical warnings?', expectedConcepts: ['Never rely on color hue alone to communicate state', 'Pair color with explicit text labels, icons, or distinct patterns', 'Ensure 3:1 non-text contrast for borders, icons, and chart bars'], conceptKeywords: [['color alone', 'hue', 'color-blind'], ['label', 'icon', 'text', 'pattern', 'redundant'], ['3:1', 'contrast', 'border', 'accessible']], sampleStructure: '1. Eliminate color-only signaling.\n2. Pair semantic hues with icon + concise label.\n3. Validate non-text 3:1 contrast.'),
      InterviewPrompt(id: 'ux-p5', numberLabel: 'Prompt #05', frequencyLabel: 'Medium Frequency', category: 'Handoff', question: 'Describe how you partner with engineers when a proposed interaction threatens performance or deadline.', expectedConcepts: ['Align early on user outcome vs implementation cost trade-offs', 'Propose phased MVP interaction preserving core usability', 'Co-design responsive breakpoints and reduced-motion fallbacks'], conceptKeywords: [['trade-off', 'outcome', 'cost', 'constraint'], ['mvp', 'phased', 'scope', 'preserve'], ['breakpoint', 'motion', 'collaborate', 'prototype']], sampleStructure: '1. Clarify the core user problem.\n2. Negotiate a lean V1 interaction without losing clarity.\n3. Log V2 polish in backlog.'),
    ],
    sampleResumeText: '''Maya Lin — UI/UX Designer
Skills: Figma, Design Systems, Variables, Prototyping, Wireframing, User Flows, Typography, Usability Testing, WCAG Contrast.
Experience:
- Created multi-product Figma component library with 45+ responsive components and semantic color tokens.
- Led usability interviews for mobile onboarding flow, cutting drop-off by 22%.''',
    sampleJobDescription: '''UI/UX Designer
Requirements:
- Mastery of Figma design systems, variables, and interactive prototyping.
- Proven user research synthesis, moderated usability testing, and UX microcopy.
- Strong command of WCAG accessibility, contrast standards, and developer handoff.''',
  ),
  RoleTrack(
    id: RoleId.dataAnalyst,
    name: 'Data Analyst',
    shortLabel: 'Data Analyst',
    benchmarkSummary:
        'Data Analyst tracks assess SQL fluency, metric definition, BI storytelling, Python/spreadsheet modeling, experiment sanity checks, and stakeholder clarity.',
    jobCountLabel: 'Calibrated against 108 analytics & BI role scorecards.',
    weeklyInsight:
        'Analysts who frame KPI drops using cohort segmentation and funnel conversion pass case studies 44% more often.',
    competencies: [
      Competency(id: 'da-sql', name: 'Advanced SQL', category: 'Querying', currentScore: 85, targetScore: 90, summary: 'CTEs, window functions, cohorts', keywords: ['sql', 'cte', 'window function', 'join', 'bigquery', 'snowflake', 'postgres']),
      Competency(id: 'da-bi', name: 'BI Dashboards (Tableau/Looker)', category: 'Visualization', currentScore: 78, targetScore: 85, summary: 'Executive KPIs, drill-downs', keywords: ['tableau', 'power bi', 'looker', 'dashboard', 'visualization', 'chart']),
      Competency(id: 'da-py', name: 'Python / Pandas Cleaning', category: 'Data Wrangling', currentScore: 66, targetScore: 75, summary: 'Null handling, outlier checks', keywords: ['python', 'pandas', 'numpy', 'jupyter', 'cleaning', 'etl']),
      Competency(id: 'da-stat', name: 'Hypothesis & A/B Analysis', category: 'Statistics', currentScore: 54, targetScore: 80, summary: 'p-value, confidence intervals, SRM', keywords: ['a/b test', 'statistics', 'hypothesis', 'p-value', 'confidence interval', 'significance']),
      Competency(id: 'da-kpi', name: 'Metric Trees & Funnels', category: 'Product Analytics', currentScore: 72, targetScore: 85, summary: 'Retention cohorts, north star', keywords: ['kpi', 'funnel', 'cohort', 'retention', 'ltv', 'cac', 'churn']),
      Competency(id: 'da-excel', name: 'Spreadsheets & Modeling', category: 'Financial / Ops', currentScore: 88, targetScore: 80, summary: 'Pivot tables, sensitivity models', keywords: ['excel', 'sheets', 'pivot', 'vlookup', 'xlookup', 'forecast']),
      Competency(id: 'da-etl', name: 'dbt & Data Modeling', category: 'Analytics Eng', currentScore: 44, targetScore: 70, summary: 'Fact/dim tables, schema tests', keywords: ['dbt', 'warehouse', 'star schema', 'data model', 'etl', 'airflow']),
      Competency(id: 'da-story', name: 'Executive Storytelling', category: 'Communication', currentScore: 74, targetScore: 80, summary: 'Actionable recs, caveats', keywords: ['stakeholder', 'presentation', 'storytelling', 'insights', 'recommendation']),
      Competency(id: 'da-qa', name: 'Data Quality & Auditing', category: 'Governance', currentScore: 62, targetScore: 75, summary: 'Duplicate detection, freshness', keywords: ['data quality', 'audit', 'anomaly', 'validation', 'reconciliation']),
    ],
    deliverables: [
      RoadmapDeliverable(id: 'da-d1', level: 1, title: 'SQL Retention Cohort & Funnel Query Pack', description: 'Author clean CTE + window function queries computing Day-1/7/30 retention.', estimateLabel: 'Completed', xp: 110, prLabel: 'SQL Pack v1', deliverableSummary: 'Readable, documented SQL views verified against edge-case nulls.', checklist: ['Use DENSE_RANK and LAG window functions cleanly', 'Handle timezone normalization in UTC', 'Exclude internal QA test accounts']),
      RoadmapDeliverable(id: 'da-d2', level: 2, title: 'A/B Experiment Readout & Guardrail Memo', description: 'Evaluate sample ratio mismatch, novelty effects, and segment heterogeneity.', estimateLabel: 'Due in 3 days', xp: 160, deliverableSummary: 'One-page decision memo with confidence intervals and launch recommendation.', checklist: ['Run chi-square SRM check on assignment split', 'Check guardrail metrics (latency, crash rate)', 'Report practical effect size alongside p-value']),
      RoadmapDeliverable(id: 'da-d3', level: 3, title: 'dbt Star Schema with Automated Freshness Tests', description: 'Model clean fact_orders and dim_users tables with not_null and unique assertions.', estimateLabel: 'Estimated ~4 hrs', xp: 200, deliverableSummary: 'Tested analytics layer ready for self-serve BI.', checklist: ['Separate staging, intermediate, and mart models', 'Add dbt schema tests for primary keys', 'Document metric definitions in schema.yml']),
    ],
    prompts: [
      InterviewPrompt(id: 'da-p1', numberLabel: 'Prompt #01', frequencyLabel: 'High Frequency', category: 'SQL', question: 'Explain the difference between ROW_NUMBER(), RANK(), and DENSE_RANK() with a practical business example.', expectedConcepts: ['ROW_NUMBER assigns unique sequential IDs; RANK leaves gaps on ties; DENSE_RANK leaves no gaps', 'Practical use case: deduplicating latest user event vs top-N salary/revenue tiers', 'Pair with PARTITION BY and deterministic ORDER BY tie-breakers'], conceptKeywords: [['row_number', 'rank', 'dense_rank', 'tie', 'gap'], ['dedup', 'latest', 'top', 'example', 'tier'], ['partition by', 'order by', 'tie-breaker', 'deterministic']], sampleStructure: '1. Contrast tie behavior of all 3 functions.\n2. Give latest-login deduplication vs top-3 product example.\n3. Mention deterministic ORDER BY tie-breakers.'),
      InterviewPrompt(id: 'da-p2', numberLabel: 'Prompt #02', frequencyLabel: 'High Frequency', category: 'Product Metrics', question: 'Daily Active Users (DAU) dropped 12% yesterday. How do you systematically investigate the root cause?', expectedConcepts: ['First verify telemetry/pipeline freshness and logging outages before assuming user behavior change', 'Slice by platform (iOS/Android/Web), region, acquisition channel, and new vs returning users', 'Check recent app releases, marketing shifts, and calendar/holiday seasonality'], conceptKeywords: [['pipeline', 'logging', 'tracking', 'data quality', 'outage'], ['segment', 'platform', 'ios', 'android', 'country', 'cohort'], ['release', 'deploy', 'seasonality', 'holiday', 'funnel']], sampleStructure: '1. Rule out tracking/ETL breakages first.\n2. Segment drop across platform, geo, and tenure.\n3. Correlate with deploys or external events.'),
      InterviewPrompt(id: 'da-p3', numberLabel: 'Prompt #03', frequencyLabel: 'High Frequency', category: 'Experimentation', question: 'An A/B test reaches statistical significance (p < 0.05) on day 2. Should you ship immediately?', expectedConcepts: ['Warn against peeking / multiple testing inflation on early sample sizes', 'Wait for pre-calculated sample size / power and full weekly seasonality cycle', 'Check Sample Ratio Mismatch (SRM), novelty effect, and guardrail metrics'], conceptKeywords: [['peek', 'early', 'multiple testing', 'alpha', 'false positive'], ['sample size', 'power', 'week', 'cycle', 'seasonality'], ['srm', 'novelty', 'guardrail', 'segment']], sampleStructure: '1. Explain peeking bias inflating false positives.\n2. Run full pre-registered horizon (1–2 weeks).\n3. Validate SRM and guardrail metrics.'),
      InterviewPrompt(id: 'da-p4', numberLabel: 'Prompt #04', frequencyLabel: 'Medium Frequency', category: 'Visualization', question: 'How do you design an executive KPI dashboard so leaders can act within 30 seconds?', expectedConcepts: ['Lead with 3–5 North Star & driver metrics with clear period-over-period comparisons', 'Provide contextual benchmarks/targets and avoid cluttered chart junk', 'Enable drill-down filters by region/segment without overwhelming initial canvas'], conceptKeywords: [['north star', 'comparison', 'target', 'yoy', 'wow'], ['clutter', 'hierarchy', 'clarity', 'actionable'], ['filter', 'drill', 'segment', 'context']], sampleStructure: '1. Top row: KPIs vs target & prior period.\n2. Middle: trend + driver breakdown.\n3. Bottom: segment filters for drill-down.'),
      InterviewPrompt(id: 'da-p5', numberLabel: 'Prompt #05', frequencyLabel: 'Medium Frequency', category: 'Data Modeling', question: 'Why is a star schema (fact + dimension tables) preferred for BI reporting over raw normalized logs?', expectedConcepts: ['Simplifies analytical joins and accelerates aggregation queries in column stores', 'Prevents double-counting / fan-out traps when joining multiple 1:N tables', 'Provides consistent conformed dimensions across departments'], conceptKeywords: [['fact', 'dimension', 'join', 'aggregation', 'column'], ['fan-out', 'double count', 'grain', 'cardinality'], ['consistent', 'conformed', 'self-serve', 'bi']], sampleStructure: '1. Define grain of fact tables vs descriptive dimensions.\n2. Avoid fan-out join errors and speed BI queries.\n3. Standardize conformed metrics.'),
    ],
    sampleResumeText: '''Devon Brooks — Data Analyst
Skills: SQL (PostgreSQL, BigQuery), Tableau, Excel, Python (Pandas), Funnel & Cohort Analysis, KPI Dashboards.
Experience:
- Built weekly executive retention dashboards in Tableau tracking sign-up to activation conversion.
- Automated SQL cohort queries reducing recurring reporting prep time by 6 hours/week.''',
    sampleJobDescription: '''Data Analyst
Requirements:
- Advanced SQL (CTEs, window functions) and BI storytelling (Tableau/Looker).
- Strong foundation in A/B testing, statistical significance, and metric trees.
- Python/Pandas data cleaning and familiarity with dbt star-schema modeling.''',
  ),
  RoleTrack(
    id: RoleId.dataScientist,
    name: 'Data Scientist',
    shortLabel: 'Data Scientist',
    benchmarkSummary:
        'Data Science roles test statistical inference, feature engineering, ML model selection, offline/online evaluation, and production deployment.',
    jobCountLabel: 'Calibrated against 92 ML & applied data science rubrics.',
    weeklyInsight:
        'Candidates who link model metrics (PR-AUC, calibration) directly to business cost trade-offs stand out immediately.',
    competencies: [
      Competency(id: 'ds-ml', name: 'Supervised ML & Ensembles', category: 'Modeling', currentScore: 82, targetScore: 85, summary: 'XGBoost, regularization, bias-variance', keywords: ['machine learning', 'xgboost', 'random forest', 'scikit-learn', 'regression', 'classification']),
      Competency(id: 'ds-stat', name: 'Statistical Inference', category: 'Statistics', currentScore: 76, targetScore: 85, summary: 'Bayes, hypothesis tests, power', keywords: ['statistics', 'bayesian', 'hypothesis', 'p-value', 'power', 'causal']),
      Competency(id: 'ds-py', name: 'Python & Scientific Stack', category: 'Programming', currentScore: 88, targetScore: 85, summary: 'Pandas, NumPy, PyTorch, SQL', keywords: ['python', 'pandas', 'numpy', 'pytorch', 'scipy', 'sql']),
      Competency(id: 'ds-feat', name: 'Feature Engineering & Leakage', category: 'Data Prep', currentScore: 64, targetScore: 85, summary: 'Time-split CV, target encoding', keywords: ['feature engineering', 'leakage', 'cross-validation', 'encoding', 'pipeline']),
      Competency(id: 'ds-eval', name: 'Model Evaluation & Calibration', category: 'Validation', currentScore: 60, targetScore: 80, summary: 'PR-AUC, log loss, threshold tuning', keywords: ['precision', 'recall', 'roc', 'pr-auc', 'f1', 'calibration', 'confusion matrix']),
      Competency(id: 'ds-exp', name: 'Causal Inference & Uplift', category: 'Experimentation', currentScore: 48, targetScore: 75, summary: 'CUPED, DiD, propensity scores', keywords: ['causal', 'cuped', 'uplift', 'propensity', 'difference in differences']),
      Competency(id: 'ds-mlops', name: 'MLOps & Drift Monitoring', category: 'Production', currentScore: 44, targetScore: 75, summary: 'Feature stores, data drift', keywords: ['mlops', 'drift', 'mlflow', 'deployment', 'serving', 'monitoring']),
      Competency(id: 'ds-nlp', name: 'Embeddings & LLM Eval', category: 'Applied AI', currentScore: 68, targetScore: 75, summary: 'RAG evals, vector retrieval', keywords: ['llm', 'embeddings', 'nlp', 'rag', 'transformers', 'evaluation']),
      Competency(id: 'ds-comm', name: 'Business Framing', category: 'Impact', currentScore: 72, targetScore: 80, summary: 'Cost matrices, baseline heuristics', keywords: ['stakeholder', 'baseline', 'roi', 'trade-off', 'business impact']),
    ],
    deliverables: [
      RoadmapDeliverable(id: 'ds-d1', level: 1, title: 'Leakage-Free Churn Pipeline with Baseline Heuristic', description: 'Compare simple rule baseline vs regularized logistic regression and XGBoost on time-split CV.', estimateLabel: 'Completed', xp: 120, prLabel: 'Notebook + Src', deliverableSummary: 'Reproducible scikit-learn pipeline with zero future-target leakage.', checklist: ['Split train/validation chronologically', 'Fit scalers/encoders strictly inside CV folds', 'Report PR-AUC and precision@top10%']),
      RoadmapDeliverable(id: 'ds-d2', level: 2, title: 'Probability Calibration & Cost-Threshold Optimizer', description: 'Calibrate predicted probabilities with Platt/Isotonic scaling and pick threshold by profit curve.', estimateLabel: 'Due in 4 days', xp: 170, deliverableSummary: 'Expected-value decision threshold tied to false-positive vs false-negative costs.', checklist: ['Plot reliability diagram & Brier score', 'Compute expected business value across thresholds', 'Document confidence intervals via bootstrap']),
      RoadmapDeliverable(id: 'ds-d3', level: 3, title: 'Batch Inference Service with PSI Drift Alerts', description: 'Package model artifacts with FastAPI/MLflow and monitor feature distribution shifts.', estimateLabel: 'Estimated ~5 hrs', xp: 220, deliverableSummary: 'Automated drift report comparing production features vs training baseline.', checklist: ['Pin model & feature schema versions', 'Compute Population Stability Index (PSI)', 'Trigger retrain alert on sustained calibration decay']),
    ],
    prompts: [
      InterviewPrompt(id: 'ds-p1', numberLabel: 'Prompt #01', frequencyLabel: 'High Frequency', category: 'Validation', question: 'You are classifying fraud (0.5% positive rate). Why is Accuracy misleading and what metrics do you use?', expectedConcepts: ['A trivial all-negative model gets 99.5% accuracy while catching zero fraud', 'Use Precision-Recall AUC (PR-AUC), F1/F-beta, and precision at operational review capacity', 'Tune decision threshold using asymmetric cost matrix of false negatives vs false positives'], conceptKeywords: [['imbalance', 'trivial', '99.5', 'majority'], ['pr-auc', 'precision', 'recall', 'f1', 'recall@k'], ['threshold', 'cost', 'false negative', 'false positive', 'capacity']], sampleStructure: '1. Show majority-class accuracy trap.\n2. Recommend PR-AUC + Precision@K.\n3. Tie threshold to review capacity & fraud cost.'),
      InterviewPrompt(id: 'ds-p2', numberLabel: 'Prompt #02', frequencyLabel: 'High Frequency', category: 'Data Prep', question: 'Explain target leakage in time-series churn prediction and how you prevent it.', expectedConcepts: ['Leakage occurs when future post-cutoff information or full-dataset statistics enter training features', 'Enforce strict observation cutoff windows and chronological train/val splits', 'Fit imputers, scalers, and target encoders inside training folds only'], conceptKeywords: [['future', 'cutoff', 'leakage', 'post'], ['chronological', 'time split', 'window', 'temporal'], ['pipeline', 'fold', 'fit', 'transform', 'target encoding']], sampleStructure: '1. Define temporal leakage with concrete example.\n2. Use strict point-in-time feature cutoffs.\n3. Wrap preprocessing inside CV Pipeline.'),
      InterviewPrompt(id: 'ds-p3', numberLabel: 'Prompt #03', frequencyLabel: 'Medium Frequency', category: 'Experimentation', question: 'How does CUPED reduce variance in online experiments without biasing treatment estimates?', expectedConcepts: ['Uses pre-experiment covariate correlated with outcome metric to adjust post-experiment residuals', 'Preserves unbiasedness because pre-period data is independent of random assignment', 'Shortens experiment duration or increases statistical power for the same sample size'], conceptKeywords: [['pre-experiment', 'covariate', 'variance', 'residual'], ['unbiased', 'independent', 'random', 'assignment'], ['power', 'duration', 'sample size', 'sensitivity']], sampleStructure: '1. Regress outcome on pre-experiment covariate.\n2. Explain unbiasedness via randomization independence.\n3. Highlight faster experiment velocity.'),
      InterviewPrompt(id: 'ds-p4', numberLabel: 'Prompt #04', frequencyLabel: 'High Frequency', category: 'Modeling', question: 'Compare Gradient Boosted Trees (XGBoost) vs Neural Networks on tabular business datasets.', expectedConcepts: ['GBDTs excel on heterogeneous tabular data with minimal tuning and handle missing values natively', 'Neural networks require larger scale, careful normalization, and shine on unstructured/multimodal inputs', 'Highlight interpretability (SHAP), training speed, and inference latency trade-offs'], conceptKeywords: [['tabular', 'missing', 'xgboost', 'tree', 'gbdt'], ['scale', 'normalization', 'unstructured', 'embedding', 'neural'], ['shap', 'interpret', 'latency', 'tuning']], sampleStructure: '1. Why GBDTs dominate medium tabular data.\n2. When deep/multimodal nets win.\n3. Compare SHAP explainability and serving cost.'),
      InterviewPrompt(id: 'ds-p5', numberLabel: 'Prompt #05', frequencyLabel: 'Medium Frequency', category: 'Production', question: 'How do you monitor a deployed ML model when ground-truth labels arrive 30 days late?', expectedConcepts: ['Track input feature drift (PSI, KS test) and prediction score distribution shifts immediately', 'Monitor proxy business metrics and data pipeline null/schema anomalies', 'Schedule delayed label backfills to audit calibration and trigger retraining'], conceptKeywords: [['feature drift', 'psi', 'distribution', 'prediction'], ['proxy', 'schema', 'null', 'anomaly'], ['delayed', 'backfill', 'calibration', 'retrain']], sampleStructure: '1. Monitor covariate & prediction drift in real time.\n2. Track immediate proxy signals and schema health.\n3. Backfill delayed labels for calibration audits.'),
    ],
    sampleResumeText: '''Priya Nair — Data Scientist
Skills: Python, Pandas, NumPy, scikit-learn, XGBoost, PyTorch, SQL, Statistical Inference, Experimentation.
Experience:
- Built customer propensity model using XGBoost and chronological validation improving campaign ROI by 18%.
- Designed Python feature pipelines and SQL cohorts across 2M user records.''',
    sampleJobDescription: '''Data Scientist
Requirements:
- Strong Python, SQL, supervised ML (XGBoost/scikit-learn), and statistical inference.
- Rigorous feature engineering, leakage prevention, and imbalanced metric evaluation (PR-AUC, calibration).
- Causal experimentation (CUPED) and production MLOps drift monitoring.''',
  ),
  RoleTrack(
    id: RoleId.productDesigner,
    name: 'Product Designer',
    shortLabel: 'Product Design',
    benchmarkSummary:
        'Product Designer benchmarks balance product strategy, problem framing, end-to-end UX execution, metrics literacy, and cross-functional leadership.',
    jobCountLabel: 'Calibrated against 88 senior product design role scorecards.',
    weeklyInsight:
        'Product designers who tie design decisions to activation or retention hypotheses pass portfolio reviews 2x faster.',
    competencies: [
      Competency(id: 'pd-strat', name: 'Product Strategy & Framing', category: 'Product Sense', currentScore: 80, targetScore: 85, summary: 'Problem scoping, tradeoffs', keywords: ['product strategy', 'problem framing', 'roadmap', 'prioritization', 'trade-off']),
      Competency(id: 'pd-ux', name: 'End-to-End Interaction UX', category: 'Craft', currentScore: 84, targetScore: 85, summary: 'Core loops, edge states', keywords: ['interaction', 'ux', 'flows', 'wireframes', 'onboarding', 'mobile']),
      Competency(id: 'pd-sys', name: 'Design Systems & UI Polish', category: 'Visual Craft', currentScore: 78, targetScore: 85, summary: 'Figma tokens, hierarchy', keywords: ['figma', 'design system', 'visual design', 'typography', 'tokens']),
      Competency(id: 'pd-met', name: 'Metrics & Experimentation', category: 'Analytical Rigor', currentScore: 56, targetScore: 80, summary: 'Funnel hypotheses, A/B impact', keywords: ['metrics', 'kpi', 'conversion', 'retention', 'a/b test', 'funnel']),
      Competency(id: 'pd-res', name: 'Continuous Discovery', category: 'Research', currentScore: 68, targetScore: 80, summary: 'Customer interviews, JTBD', keywords: ['research', 'jtbd', 'interviews', 'usability', 'synthesis']),
      Competency(id: 'pd-proto', name: 'Rapid Prototyping', category: 'Validation', currentScore: 74, targetScore: 75, summary: 'Clickable tests, high-fidelity', keywords: ['prototype', 'figma', 'validation', 'iteration']),
      Competency(id: 'pd-a11y', name: 'Inclusive & Accessible UX', category: 'Standards', currentScore: 50, targetScore: 75, summary: 'WCAG AA, keyboard & touch', keywords: ['accessibility', 'wcag', 'inclusive', 'contrast', 'touch target']),
      Competency(id: 'pd-story', name: 'Case Study Storytelling', category: 'Communication', currentScore: 70, targetScore: 80, summary: 'Narrative, outcomes, learnings', keywords: ['case study', 'storytelling', 'stakeholder', 'critique', 'presentation']),
      Competency(id: 'pd-eng', name: 'PM & Eng Collaboration', category: 'Execution', currentScore: 76, targetScore: 80, summary: 'Scope slicing, QA sign-off', keywords: ['cross-functional', 'pm', 'engineering', 'handoff', 'qa']),
    ],
    deliverables: [
      RoadmapDeliverable(id: 'pd-d1', level: 1, title: 'Problem Statement & Hypothesis One-Pager', description: 'Frame user pain, business objective, non-goals, and measurable success criteria.', estimateLabel: 'Completed', xp: 110, prLabel: 'Brief v1', deliverableSummary: 'Aligned PM + Design brief cutting scope thrash before wireframing.', checklist: ['Define primary user persona and job-to-be-done', 'Pair target metric with counter-metric guardrail', 'List explicit V1 non-goals']),
      RoadmapDeliverable(id: 'pd-d2', level: 2, title: 'Activation Funnel Redesign & Experiment Spec', description: 'Ship streamlined 3-step onboarding prototype with instrumented conversion events.', estimateLabel: 'Due in 4 days', xp: 170, deliverableSummary: 'Interactive Figma spec + analytics event taxonomy.', checklist: ['Eliminate non-essential form fields before value moment', 'Design empty state with 1-click sample template', 'Define event names for drop-off tracking']),
      RoadmapDeliverable(id: 'pd-d3', level: 3, title: 'Portfolio Outcome Case Study & Critique Deck', description: 'Structure narrative around constraints, rejected alternatives, and post-launch data.', estimateLabel: 'Estimated ~4 hrs', xp: 200, deliverableSummary: 'Recruiter-ready 10-minute walkthrough presentation.', checklist: ['Show 2 discarded explorations and why they failed', 'Quantify before/after impact honestly', 'Highlight engineering collaboration trade-offs']),
    ],
    prompts: [
      InterviewPrompt(id: 'pd-p1', numberLabel: 'Prompt #01', frequencyLabel: 'High Frequency', category: 'Product Sense', question: 'How do you decide what to cut when engineering tells you your ideal design takes 6 weeks instead of 2?', expectedConcepts: ['Protect the core user value and critical usability path over secondary polish', 'Slice scope into V1 validation release + V2 enhancements', 'Use existing system components instead of custom one-off widgets'], conceptKeywords: [['core', 'value', 'critical', 'usability'], ['v1', 'phased', 'slice', 'ship', 'learn'], ['design system', 'existing', 'reuse', 'custom']], sampleStructure: '1. Re-anchor on core user outcome.\n2. Swap bespoke UI for existing system patterns.\n3. Sequence polish into V2 post-validation.'),
      InterviewPrompt(id: 'pd-p2', numberLabel: 'Prompt #02', frequencyLabel: 'High Frequency', category: 'Metrics', question: 'Users finish onboarding, yet Day-7 retention is flat. How do you diagnose the design gap?', expectedConcepts: ['Audit whether onboarding teaches UI clicks rather than delivering real first value (aha moment)', 'Combine funnel drop-off analytics with qualitative session replays/interviews', 'Test re-engagement triggers and empty-state templates'], conceptKeywords: [['value', 'aha', 'habit', 'outcome'], ['qualitative', 'interview', 'replay', 'funnel', 'data'], ['empty state', 'template', 'trigger', 'loop']], sampleStructure: '1. Distinguish setup completion vs value realization.\n2. Pair drop-off logs with user interviews.\n3. Redesign first-use template & return loop.'),
      InterviewPrompt(id: 'pd-p3', numberLabel: 'Prompt #03', frequencyLabel: 'Medium Frequency', category: 'Critique', question: 'How do you structure a design critique so you get actionable feedback instead of subjective opinions?', expectedConcepts: ['State project stage, target user, goal, and specific questions upfront', 'Anchor feedback to user goals and heuristics rather than personal taste', 'Timebox discussion and capture decisions vs open follow-ups'], conceptKeywords: [['stage', 'goal', 'context', 'question'], ['heuristic', 'user', 'objective', 'taste'], ['decision', 'follow-up', 'action']], sampleStructure: '1. Set context, fidelity stage, and feedback focus.\n2. Steer comments toward user goals.\n3. Summarize next steps.'),
      InterviewPrompt(id: 'pd-p4', numberLabel: 'Prompt #04', frequencyLabel: 'High Frequency', category: 'Craft', question: 'Walk through designing a mobile-first dashboard without hiding critical actions or overwhelming small screens.', expectedConcepts: ['Prioritize single primary focal metric and ergonomic bottom thumb actions', 'Use progressive disclosure (summary cards -> detail sheets) instead of dense tables', 'Respect 44px touch targets and generous spacing'], conceptKeywords: [['focal', 'priority', 'thumb', 'bottom'], ['progressive disclosure', 'sheet', 'summary', 'hierarchy'], ['44px', 'touch target', 'spacing', 'legibility']], sampleStructure: '1. Rank user tasks by frequency.\n2. Surface primary action in thumb zone.\n3. Move secondary config into sheets.'),
      InterviewPrompt(id: 'pd-p5', numberLabel: 'Prompt #05', frequencyLabel: 'Medium Frequency', category: 'Accessibility', question: 'How do you balance bold brand aesthetics with strict WCAG AA accessibility requirements?', expectedConcepts: ['Reserve high-saturation brand colors for large accents while keeping body text high-contrast', 'Validate contrast tokens early in Figma so brand & accessibility never collide late', 'Use typography scale, spacing, and motion restraint for distinctive feel'], conceptKeywords: [['contrast', 'body text', 'accent', 'surface'], ['early', 'tokens', 'figma', 'validate'], ['typography', 'spacing', 'hierarchy']], sampleStructure: '1. Keep neutral reading surfaces high-contrast.\n2. Concentrate brand accent on focused actions.\n3. Enforce token contrast gates.'),
    ],
    sampleResumeText: '''Elena Vance — Product Designer
Skills: Product Strategy, End-to-End UX, Figma, Design Systems, Prototyping, User Interviews, Mobile & Web Flows.
Experience:
- Redesigned B2B workspace onboarding and dashboard navigation, improving Day-1 activation by 19%.
- Collaborated with PM and React engineers to ship accessible multi-theme UI primitives.''',
    sampleJobDescription: '''Product Designer
Requirements:
- End-to-end product design ownership from problem framing to shipped UI polish.
- Strong Figma systems craft, rapid prototyping, and continuous user discovery.
- Fluency in product metrics, A/B experimentation, and WCAG AA accessibility.''',
  ),
];

RoleTrack getRoleById(RoleId roleId) {
  return kRoleTracks.firstWhere(
    (r) => r.id == roleId,
    orElse: () => kRoleTracks.first,
  );
}

SkilloraState initialSkilloraState() {
  return const SkilloraState(
    activeRoleId: RoleId.frontendDeveloper,
    profile: UserProfile(
      fullName: 'Jordan Lee',
      degree: 'B.S. Computer Science',
      graduationYear: '2026',
      experienceLevel: 'Student / Intern',
      customSkills: ['JavaScript', 'React', 'CSS', 'TypeScript', 'Vite'],
      signedIn: false,
    ),
    resumeTextByRole: {},
    resumeFileNameByRole: {},
    jdTextByRole: {},
    competencyOverrides: {},
    completedDeliverables: {
      'fe-d1': true,
      'fe-d2': true,
      'fe-d3': true,
      'fe-d5': true,
      'be-d1': true,
      'be-d2': true,
      'fs-d1': true,
      'swe-d1': true,
      'ux-d1': true,
      'da-d1': true,
      'ds-d1': true,
      'pd-d1': true,
    },
    interviewDrafts: {},
    savedPromptIds: {'fe-p5': true},
    evaluations: [
      EvaluatedPractice(
        id: 'eval-init-1',
        roleId: RoleId.frontendDeveloper,
        promptId: 'fe-p2',
        promptNumber: 'Prompt #02',
        question: 'Explain Virtual DOM reconciliation and keys',
        answerText:
            'React builds a virtual fiber tree and reconciles differences in O(n) by comparing element types and keys at the same level. Using stable unique IDs lets React preserve component state across reorders instead of reusing wrong DOM nodes.',
        score: 88,
        coveredConcepts: [
          'Fiber tree diffing compares element types and keys level-by-level in O(n) heuristic',
          'Stable unique IDs preserve component state and minimize unnecessary DOM mutations',
        ],
        missedConcepts: [
          'Array index keys cause state mismatch and DOM node reuse bugs when items reorder or insert',
        ],
        feedbackSummary:
            'Covered fiber tree traversal and heuristic assumptions. Missed: key re-order index mutation edge cases under heavy re-renders.',
        evaluatedAt: '2 hours ago',
      ),
      EvaluatedPractice(
        id: 'eval-init-2',
        roleId: RoleId.frontendDeveloper,
        promptId: 'fe-p4',
        promptNumber: 'Prompt #04',
        question: 'Implement WCAG compliant modal keyboard trap',
        answerText:
            'A modal should listen for Escape to close and set role="dialog" with aria-modal="true" so screen readers isolate the overlay.',
        score: 65,
        coveredConcepts: [
          'Close on Escape key with proper aria-modal="true" and role="dialog" semantics',
        ],
        missedConcepts: [
          'Query focusable elements inside dialog and wrap Tab / Shift+Tab at boundaries',
          'Capture document.activeElement before open and restore focus to trigger element on unmount',
        ],
        feedbackSummary:
            'Handled Escape key listener properly. Missed: shift+tab reverse loop wrapping and returning focus to original trigger element upon dismissal.',
        evaluatedAt: 'Yesterday',
      ),
    ],
    notifications: [
      ActivityNotification(
        id: 'notif-1',
        title: 'Industry Benchmark Synced',
        detail:
            'Frontend Developer scorecard calibrated against 142 live role specs.',
        timestamp: 'Today',
      ),
      ActivityNotification(
        id: 'notif-2',
        title: 'PR #24 Deliverable Verified',
        detail:
            'Zustand store migration marked complete (+150 Readiness XP).',
        timestamp: 'Yesterday',
      ),
    ],
  );
}

RoleMetrics computeRoleMetrics(RoleTrack role, SkilloraState state) {
  final overrides = state.competencyOverrides[role.id] ?? const {};
  final competencies = role.competencies
      .map((c) => c.copyWith(currentScore: overrides[c.id] ?? c.currentScore))
      .toList();

  final avgScore = (competencies.fold<int>(0, (acc, c) => acc + c.currentScore) /
          math.max(1, competencies.length))
      .round();
  final avgTarget = (competencies.fold<int>(0, (acc, c) => acc + c.targetScore) /
          math.max(1, competencies.length))
      .round();

  final matchedCount =
      competencies.where((c) => c.status == CompetencyStatus.matched).length;
  final partialCount =
      competencies.where((c) => c.status == CompetencyStatus.partial).length;
  final missingCount =
      competencies.where((c) => c.status == CompetencyStatus.missing).length;

  final totalDeliverables = role.deliverables.length;
  final completedCount = role.deliverables
      .where((d) => state.completedDeliverables[d.id] == true)
      .length;
  final roadmapPct =
      ((completedCount / math.max(1, totalDeliverables)) * 100).round();
  final xpEarned = role.deliverables.fold<int>(
    0,
    (sum, d) => sum + (state.completedDeliverables[d.id] == true ? d.xp : 0),
  );

  final roleEvaluations =
      state.evaluations.where((e) => e.roleId == role.id).toList();
  final masteredPromptIds = roleEvaluations
      .where((e) => e.score >= 75)
      .map((e) => e.promptId)
      .toSet();

  return RoleMetrics(
    competencies: competencies,
    readinessScore: avgScore,
    targetScore: avgTarget,
    matchedCount: matchedCount,
    partialCount: partialCount,
    missingCount: missingCount,
    totalDeliverables: totalDeliverables,
    completedCount: completedCount,
    roadmapPct: roadmapPct,
    xpEarned: xpEarned,
    masteredCount: masteredPromptIds.length,
    roleEvaluations: roleEvaluations,
  );
}
