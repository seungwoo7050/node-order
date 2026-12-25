<p align="center">
  <h1 align="center">node-order</h1>
  <p align="center"><b>소규모 판매자를 위한 온라인 쇼핑몰 및 백오피스 웹 서비스</b></p>
  <p align="center">
    <a href="https://shop.161-33-38-36.sslip.io/shop"><b>라이브 데모</b></a> |
    <a href="https://shop.161-33-38-36.sslip.io/admin"><b>관리자 콘솔 데모 (kim / 1234)</b></a>
  </p>
  <p align="center">
    NestJS | Next.js 16 (App Router) | Prisma 7 | PostgreSQL 17 | Redis 7 | Toss Payments | Stripe | MCP | Caddy | Docker | OCI | Cloudflare R2<br>
    단위, 통합, E2E 테스트 | 단일 1GB VM Caddy Blue/Green 무중단 배포
  </p>
</p>

---

## 미리보기

| 스토어프론트 (데스크톱 `1280x720`) | 스토어프론트 (모바일 `390x844`) |
| :---: | :---: |
| <img src="docs/assets/storefront-desktop.png" alt="데스크톱 스토어프론트 카탈로그" width="600"> | <img src="docs/assets/storefront-mobile.png" alt="모바일 스토어프론트 카탈로그" width="210"> |

| 관리자 콘솔 대시보드 (`/admin`) | PG 일일 대사 콘솔 (`/admin/reconciliation`) |
| :---: | :---: |
| <img src="docs/assets/admin-dashboard.png" alt="관리자 콘솔 대시보드" width="430"> | <img src="docs/assets/admin-reconciliation.png" alt="PG 일일 대사 현황" width="430"> |

<details>
<summary>주문 및 결제 흐름 미리보기 펼치기 (장바구니, 고객 주문 타임라인)</summary>

| 장바구니 및 체크아웃 (`/cart`) | 고객 주문 상세 및 상태 타임라인 (`/me/orders`) |
| :---: | :---: |
| <img src="docs/assets/checkout-cart.png" alt="장바구니 및 비회원/회원 주문 화면" width="430"> | <img src="docs/assets/order-timeline.png" alt="고객 주문 상세 및 진행 타임라인" width="430"> |

</details>

<details>
<summary>3종 스토어프론트 테마 비교 펼치기 (editorial-atelier, muji-hara, zavanas-archive)</summary>

<p align="center"><img src="docs/assets/themes-compare.png" alt="editorial-atelier, muji-hara, zavanas-archive 3종 테마 비교" width="880"></p>

- [`editorial-atelier` (기본)](https://shop.161-33-38-36.sslip.io/shop?design=editorial-atelier): 좌측 고정 카테고리 트리, 2:3 룩북 그리드
- [`muji-hara`](https://shop.161-33-38-36.sslip.io/shop?design=muji-hara): 상단 4분할 탭, 1:1 정방형 격자
- [`zavanas-archive`](https://shop.161-33-38-36.sslip.io/shop?design=zavanas-archive): 인라인 텍스트 필터, 1:1 테두리 카드

</details>

- **데모 안내**: [로그인](https://shop.161-33-38-36.sslip.io/login)에서 읽기 전용 데모 관리자 또는 `kim / 1234` 계정으로 둘러볼 수 있습니다. 매일 03:30 KST 데이터베이스 백업이 성공하면 04:00 KST에 상품과 데모 주문을 초기 상태로 복원합니다. 결제는 테스트 모드로 동작합니다.

---

## 제품 개요

외주 개발이나 무거운 유료 SaaS 없이 **1인 판매자와 소규모 브랜드가 바로 상점을 열어 운영할 수 있도록 만든 독립형 커머스 솔루션**입니다. 상품과 다차원 옵션(색상, 사이즈) 등록부터 한글 오타 보정 검색, 회원 및 비회원 주문, 쿠폰과 리뷰, 다중 PG 결제, 배송과 반품 상태 기계, PG 일일 대사, AI 비서(MCP) 연동, 단일 1GB VM 무중단 배포까지 상점 운영의 전 주기를 한 시스템에 담았습니다.

- 인기 상품과 옵션(`ProductVariant`), 쿠폰에 결제가 동시에 몰릴 때 초과 판매와 데드락이 생기지 않도록 상품과 옵션 ID 오름차순 및 쿠폰 행 비관적 잠금(`SELECT ... FOR UPDATE`), 주문-PG 트랜잭션 분리, Transactional Outbox를 적용했습니다.
- 토스페이먼츠 결제위젯과 Stripe를 공통 `PaymentGateway` 인터페이스로 연동하고, 결제 금액 검증과 웹훅 원천 역조회, `unknownOutcome` 안전 환불, 매일 04:00 KST 5종 불일치 전수 대사 배치를 실행합니다.
- 단일 Oracle Cloud Always Free VM(1 vCPU, 1GB RAM) 안에서 7개 Docker 컨테이너와 Caddy Blue/Green 슬롯을 메모리 예산 가드 아래 무중단 전환합니다.
- 별도 검색 클러스터 없이 PostgreSQL 2-gram `tsvector` GIN + 3-gram `pg_trgm` 오타 보정 + 1글자 prefix 3단 하이브리드 검색을 구현하고, 하나의 커머스 ViewModel 위에서 3종 스토어프론트 디자인을 재배포 없이 전환합니다.

---

## 시스템 아키텍처

```mermaid
flowchart TD
    subgraph Client["클라이언트"]
        User["고객 (회원 / 비회원)"]
        Admin["판매자 / 관리자"]
        Agent["AI 에이전트 (MCP)"]
    end

    subgraph OCI["Oracle Cloud Always Free VM (1 vCPU, 1GB RAM, Docker Compose)"]
        Caddy["Caddy 2 리버스 프록시<br/>HTTPS, Blue/Green 전환, /metrics* 404 차단"]
        WebSlot["Next.js 16 (Blue / Green)<br/>3종 테마 스토어, 관리자 콘솔"]
        ApiSlot["NestJS Core API (Blue / Green)<br/>주문, 결제, 이행, 검색, MCP"]
        PG[("PostgreSQL 17<br/>RLS (order_app/order_owner), FOR UPDATE,<br/>Outbox, pg_trgm, Advisory Leader Lock")]
        Redis[("Redis 7<br/>BullMQ 메일 큐, Socket.IO Adapter,<br/>설정 Pub/Sub, 캐시, Rate Limit")]
        Obs["Prometheus + Alertmanager<br/>file_sd 스크랩, 14개 경보 규칙"]
    end

    R2[("Cloudflare R2<br/>상품 이미지, 03:30 KST DB 백업")]
    PGExt["외부 PG<br/>Toss Payments, Stripe"]
    ExtAPI["외부 API (선택 폴백 지원)<br/>도로명주소, GitHub OAuth, Anthropic LLM, Sentry"]

    User & Admin -->|HTTPS| Caddy
    Agent -->|Bearer PAT| Caddy
    PGExt -->|Stripe Webhook| Caddy
    Caddy -->|WEB_HOST / deploy_slot| WebSlot
    Caddy -->|API_HOST / X-Deploy-Slot-Token| ApiSlot

    WebSlot -->|REST / tRPC| ApiSlot
    User & Admin -.->|Presigned PUT / GET| R2
    ApiSlot --> PG
    ApiSlot --> Redis
    ApiSlot --> R2
    ApiSlot --> PGExt
    ApiSlot --> ExtAPI
    Obs -.->|내부 스크랩| ApiSlot
```

*(운영 스토리지는 Cloudflare R2를 사용하며, `RustFS`는 로컬 Docker 개발 및 CI 테스트 환경에서만 사용합니다.)*

---

## 주요 기능

### 1. 고객 쇼핑몰 (`order-console-next`)
- **다중 스토어프론트 및 옵션 선택**: 3종 테마 렌더링, 2단계 계층 카테고리 필터, 최신순/가격순/리뷰순 정렬, 색상과 사이즈 옵션(`ProductVariant`)별 재고 확인
- **실시간 상품 검색**: 디바운스 자동완성, 오타 보정 검색 결과 페이지, HyperLogLog로 스팸을 거른 인기 검색어 순위
- **회원 및 비회원 주문과 도로명주소 검색**: 회원가입 시 기본 배송지 자동 채움, 비회원 주문(주문번호와 비밀번호로 조회), 행안부 도로명주소 API 및 58건 내장 주소 사전 폴백 모달
- **쿠폰과 구매확정 리뷰**: 장바구니 정액 및 정률 할인 쿠폰 검증, 구매확정 주문 품목에 대한 별점과 후기 작성
- **결제, 배송 추적, 반품**: 토스페이먼츠 결제위젯 및 Stripe 연동, 주문 상태 타임라인, 배송 완료 후 7일 이내 반품 신청 및 왕복 배송비 공제 환불

### 2. 관리자 콘솔 (`/admin`)
- **데이터 출처 분리 대시보드**: 상단 필터(전체 합산 / 시드 이후 실유입 / 시드 초기 데이터)로 데모 샘플 주문과 실유입 지표를 분리 집계
- **카탈로그, 프로모션, 회원 관리**: 상품 및 옵션(SKU) 빌더, LLM 설명 초안 생성, 2단계 카테고리 트리 관리, 쿠폰 발행, 리뷰 관리, 회원 정지 및 익명화
- **주문 이행(Fulfillment) 및 PG 대사**: 회원 및 비회원 주문 조회, 운송장 등록 및 반품 승인/거절, 토스/Stripe 거래 내역과 내부 DB 일일 대사
- **상점 브랜딩과 시스템 및 API 설정**: 상점명, 기본 스토어 디자인, 공지 문구 설정(`If-Match` 낙관적 잠금), AES-256-GCM 암호화 API 키 저장, 유료 API 차단 및 503 점검 모드 스위치

### 3. 판매자용 AI MCP 서버 (`POST /mcp`)
- 공식 `@modelcontextprotocol/sdk`로 구현한 Stateless Streamable HTTP 엔드포인트로 Claude Code 등 MCP 클라이언트에서 상점 운영 업무 수행
- **지원 도구 11종**: 미처리 주문 조회(`list_pending_work`), 주문 검색(`search_orders`), 송장 등록(`register_shipment`), 반품 승인(`approve_return`), 재고 조정(`adjust_stock`) 등 읽기 6종, 쓰기 5종
- **보안 및 감사**: SHA-256 PAT 스코프(`read`, `write`, `pii`) 분리, 쓰기 전 감사 행 선기록(Fail-Closed `mcp_audit_log`), 구조화 JSON 비신뢰 필드 표기(`{ untrustedFields, notice, data }`)

---

## 핵심 기술 의사결정

### 1. 주문, 옵션, 쿠폰 3중 정렬 비관적 잠금, 외부 PG 분리 및 Transactional Outbox

- **문제**: 한정 수량 상품과 옵션(`ProductVariant`), 선착순 쿠폰에 결제가 동시에 몰리면 초과 판매와 잠금 순서 역전 데드락이 발생합니다. DB 트랜잭션 안에서 외부 PG 승인을 기다리면 PG 지연이 DB 커넥션 풀 고갈로 이어지고, 반대로 커밋 직후 프로세스가 종료되면 주문 알림이 유실됩니다.
- **해결**:
  - **고정 순서 비관적 잠금과 상위 재고 동기화**: [`OrdersService.placeOrder`](order-api-nest/src/orders/orders.service.ts)가 단일 트랜잭션에서 `products`와 `product_variants`를 ID 오름차순 `SELECT ... FOR UPDATE`로, 이어서 `coupons`를 코드 기준 `SELECT ... FOR UPDATE`로 고정 순서 잠금한 뒤 옵션 재고, 상위 `Product.stock`, `coupons.used_count`를 원자적으로 차감합니다. 옵션이 없는 상품도 복합 PK(`order_id`, `product_id`, `variant_key`)로 일관되게 다루기 위해 `variant_key = 0` 센티넬을 둡니다.
  - **주문 예약과 PG 호출 분리 및 보상 원복**: DB 트랜잭션에서는 `Order(status='pending_payment')`, 재고 및 쿠폰 예약, `Idempotency-Key`와 요청 본문 해시(불일치 시 `422`), `outbox_events('order.created')`만 기록하고 즉시 DB 트랜잭션을 커밋한 뒤, 트랜잭션 밖에서 외부 PG 체크아웃을 호출하고 성공 시 `201 Created`를 반환합니다. 외부 PG 호출이 실패하거나 타임아웃이 나면 [`cancelUnpaidOrder`](order-api-nest/src/payments/cancel-unpaid-order.ts)가 `payments` -> `orders` 순(결제 확정과 동일한 잠금 순서)으로 잠그고 재고와 `coupons.used_count`(`GREATEST(0, used_count - 1)`)를 원복합니다([`transitions.ts`](order-api-nest/src/fulfillment/transitions.ts)).
  - **Transactional Outbox 및 Advisory 리더 선출**: [`OutboxRelay`](order-api-nest/src/outbox/outbox.relay.ts)가 `FOR UPDATE SKIP LOCKED LIMIT 20`으로 미발행 이벤트를 먼저 가져와 Socket.IO 알림(Redis Adapter)과 BullMQ 메일 큐(이벤트 ID와 생성 시각을 조합한 고유 `jobId`로 재시도 중복 발송 차단, [`mail.queue.ts`](order-api-nest/src/queue/mail.queue.ts)) 또는 선택적 `pgrelay` 웹훅으로 전달합니다. 주기 배치 리더 선출은 TTL 만료 스플릿 브레인을 피하도록 세션 바인딩 `pg_try_advisory_lock`을 사용합니다([`leader-election.ts`](order-api-nest/src/leader/leader-election.ts)).

```mermaid
sequenceDiagram
    autonumber
    actor Customer as 고객
    participant API as 주문/결제 API
    participant DB as PostgreSQL
    participant PG as Toss / Stripe
    participant Relay as OutboxRelay
    participant Worker as Socket.IO / BullMQ (Redis)

    Customer->>API: POST /orders/checkout (Idempotency-Key)
    rect rgb(240, 248, 255)
        Note over API,DB: 주문 예약 트랜잭션 (Atomic)
        API->>DB: products, variants, coupons 정렬 FOR UPDATE
        API->>DB: Order(pending_payment) + outbox_events(order.created)
    end
    API-->>Customer: 201 Created (결제 세션 URL)

    Customer->>PG: 결제 승인 진행
    PG-->>API: confirm 요청 또는 서명 Webhook
    rect rgb(240, 255, 244)
        Note over API,DB: 결제 확정 트랜잭션 (Atomic)
        API->>DB: markPaid(status=paid) + outbox_events(order.paid)
    end

    loop 500ms 폴링 (FOR UPDATE SKIP LOCKED)
        Relay->>DB: 미발행 outbox_events 20건 조회·잠금
        Relay->>Worker: Socket.IO 알림 + BullMQ 고유 jobId 메일 적재
        Relay->>DB: published_at 갱신
    end
```

- **검증**: [`checkout.e2e-spec.ts`](order-api-nest/test/checkout.e2e-spec.ts)에서 재고 5개 상품에 동시 주문 20건 요청 시 정확히 5건 성공(`201`), 15건 거절(`409`), 잔여 재고 `0`을 확인했고, 동일 `Idempotency-Key` 동시 10건 요청이 주문 1건과 Outbox 1건으로 합쳐지는 것을 검증했습니다. 쿠폰 1회 한도 예약 및 취소 복구([`coupons-reviews-35.e2e-spec.ts`](order-api-nest/test/coupons-reviews-35.e2e-spec.ts))와 옵션-상위 재고 동기화([`catalog-admin-34.e2e-spec.ts`](order-api-nest/test/catalog-admin-34.e2e-spec.ts))도 통합 테스트로 검증했습니다.

### 2. 다중 PG(Toss, Stripe) 결제 및 환불 상태 기계와 일일 전수 대사

- **문제**: 리다이렉트 쿼리 금액은 클라이언트에서 변조될 수 있고, PG 웹훅은 순서가 어긋나거나 중복 도착합니다. 또한 PG 환불 요청이 타임아웃되면 실제 출금 여부를 알 수 없는 `unknownOutcome` 상태가 생기며, 불리언 컬럼만으로는 배송, 취소, 반품의 불법 전이를 막기 어렵습니다.
- **해결**:
  - **결제 위변조 차단과 원천 역조회**: `PaymentGateway` 인터페이스로 [`TossGateway`](order-api-nest/src/payments/toss.gateway.ts)와 [`StripeGateway`](order-api-nest/src/payments/stripe.gateway.ts)를 추상화했습니다. 토스 승인은 PG 호출 전 금액을 대조하고 결정론적 `Idempotency-Key`와 웹훅 원천 재조회(`GET /v1/payments/{paymentKey}`)를 수행합니다([`toss-payments.service.ts`](order-api-nest/src/payments/toss-payments.service.ts)). Stripe는 `rawBody` 서명 검증과 `stripe_events` PK 중복 차단을 적용했습니다([`payments.service.ts`](order-api-nest/src/payments/payments.service.ts)).
  - **안전 환불과 7상태 주문 상태 기계**: [`RefundsService`](order-api-nest/src/payments/refunds.service.ts)는 `payments FOR UPDATE`로 환불 가능 잔액을 검증해 `requested` 행을 먼저 커밋한 뒤 트랜잭션 밖에서 PG 환불을 호출하고, `unknownOutcome` 시 `202`를 반환해 [`resolveStaleRefunds`](order-api-nest/src/payments/refund-resolver.ts)가 PG 역조회로 보정합니다. 주문 이행은 7개 상태 × 7개 이벤트 × 3개 주체 순수 전이 표([`order-state.ts`](order-api-nest/src/fulfillment/order-state.ts))와 조건부 `UPDATE` + `order_status_history` 기록으로 강제합니다.
  - **04:00 KST 5종 전수 대사와 `p-limit`/`p-retry`**: [`ReconciliationService`](order-api-nest/src/reconciliation/reconciliation.service.ts)가 미결 환불을 먼저 정리한 뒤 토스/Stripe 거래 목록과 내부 DB를 비교해 5종 불일치(`amount_mismatch`, `status_mismatch`, `missing_in_db`, `missing_in_pg`, `refund_mismatch`)를 기록하고 해소된 항목은 자동 마감합니다. 전수 조회 버스트는 [`pg-retry.ts`](order-api-nest/src/payments/pg-retry.ts)에서 `p-limit(4)`와 `p-retry`(`429`/`5xx` 및 `Retry-After` 준수, `4xx` 즉시 중단)로 제어합니다.
- **검증**: 로컬 HTTP 시뮬레이터(`order-api-nest/scripts/toss-sim.mjs`, `order-api-nest/scripts/stripe-sim.mjs`)에 타임아웃, 500, `429 + Retry-After`, 금액 변조, 승인-웹훅 동시 경합, 5종 불일치 시나리오를 주입해 [`toss-payments.e2e-spec.ts`](order-api-nest/test/toss-payments.e2e-spec.ts), [`fulfillment-hardening.e2e-spec.ts`](order-api-nest/test/fulfillment-hardening.e2e-spec.ts), [`reconciliation.e2e-spec.ts`](order-api-nest/test/reconciliation.e2e-spec.ts), [`pg-retry.spec.ts`](order-api-nest/src/payments/pg-retry.spec.ts)로 검증했습니다.

### 3. OCI Always Free 1GB 단일 VM Docker Caddy Blue/Green 무중단 배포 및 운영 장애 안정화

- **문제**: 상시 실행 워커(`OutboxRelay`, 리더 배치 7종, Socket.IO)와 PostgreSQL `pg_trgm`/`FOR UPDATE`를 고정비 0원으로 유지하려고 Oracle Cloud Always Free VM(`1/8 OCPU`, `952MiB` RAM + `4GiB` Swap)으로 이전한 뒤, 두 슬롯이 겹치는 Blue/Green 전환 구간에서 3가지 운영 장애가 발생했습니다. ① 콜드 부트와 R2 `HeadBucket` TLS 핸드셰이크가 1초 헬스체크를 넘겨 컨테이너가 종료됐고 ② 스왑 I/O 경합 중 Prisma 대화형 트랜잭션 기본 타임아웃(5초)이 만료되면서 트랜잭션 로컬 `set_config`가 풀려 `42501` RLS 권한 오류가 발생했으며 ③ `shop.*` 쿠키와 `api.*` XHR의 도메인 차이로 프리뷰 스모크가 구 활성 API 슬롯으로 향했습니다.
- **해결**:
  - **컨테이너 메모리 예산 CI 게이트**: 7개 상시 컨테이너(`caddy` 64m, `db(PostgreSQL 17)` 192m, `redis` 64m, `prometheus` 192m, `alertmanager` 48m, `api` 384m, `web` 192m)의 2슬롯 전환 피크 합계가 2GB 메모리 예산 상한(스왑 포함, `1712MB <= 1792MB`, 실측 7컨테이너 RSS `295.3MiB`)을 넘지 않도록 [`check-memory-budget.mjs`](monitoring/check-memory-budget.mjs)를 CI에서 검증합니다([`deploy/compose.yml`](deploy/compose.yml)).
  - **슬롯 격리 프리뷰 스모크와 전환 안정화**: [`release.sh`](deploy/release.sh)가 대기 슬롯을 올린 뒤 `web.caddy`(`deploy_slot` 쿠키)와 `api.caddy`(`X-Deploy-Slot-Token` 헤더) 양쪽을 프리뷰 라우팅으로 묶고, [`release.smoke.ts`](order-console-next/smoke/release.smoke.ts)가 브라우저 API 요청에도 `x-deploy-slot-token`을 실어 격리 검증한 뒤 트래픽을 넘깁니다(전환 전 실패 시 `release.sh abort`로 대기 슬롯을 중단하고, 전환 후 문제 시 `deploy/rollback.sh`로 즉시 복귀). `/health/ready` 타임아웃을 3초([`health.controller.ts`](order-api-nest/src/health/health.controller.ts)), Prisma 대화형 트랜잭션 타임아웃을 15초([`prisma.service.ts`](order-api-nest/src/prisma/prisma.service.ts))로 조정해 스왑 경합 구간 `42501` 오류를 해소했습니다.
  - **운영 보호 및 백업 검증**: Caddy에서 `/metrics*` 외부 접근을 404로 차단([`deploy/Caddyfile`](deploy/Caddyfile))하고, 매일 03:30 KST R2 `pg_dump` 백업(`deploy/ops/backup.sh`)과 업로드 검증이 성공해 표식 파일이 기록된 날에만 04:00 KST 데모 데이터를 초기화(`deploy/ops/reset-demo.sh`)합니다. 백업 파일의 임시 DB 복원 및 행수 점검은 별도 스크립트(`deploy/ops/restore-check.sh`)로 수행합니다.
- **검증**: CI 프로덕션 배포 워크플로에서 7개 잡(매트릭스 포함 9개 실행) 통과와 프리뷰 스모크 14초 완료를 확인했고, `promtool` 14개 경보 규칙과 메모리 예산 검증([`monitoring/test.sh`](monitoring/test.sh)), `/metrics` 17종 우회 경로 차단([`deploy/check-caddy-metrics.sh`](deploy/check-caddy-metrics.sh)), 호스트 R2 백업 및 4개 핵심 테이블(`users`, `products`, `orders`, `order_items`) 복원 스크립트 검증을 완료했습니다.

### 4. 추가 핵심 설계 요약

- **PostgreSQL RLS 행 수준 격리 및 RTR Single-Flight 인증**: DDL 전용 `order_owner`와 DML 전용 `order_app` 역할을 분리하고 [`PrismaService.asUser`](order-api-nest/src/prisma/prisma.service.ts)에서 트랜잭션 로컬 `set_config('app.user_id', ..., true)`를 주입해 타인 주문/이력/배송/반품 접근과 교차 INSERT(`42501`)를 DB 계층에서 차단합니다([`rls.e2e-spec.ts`](order-api-nest/test/rls.e2e-spec.ts)). 새로고침 시 다중 `401`로 인한 RTR 중복 갱신 로그아웃은 클라이언트 `ky` 인터셉터의 단일 `refreshing` Promise 병합([`api-client.ts`](order-console-next/lib/api-client.ts))과 서버 조건부 `revokedAt: null` 갱신 및 재사용 탐지 시 패밀리 전체 회수([`auth.service.ts`](order-api-nest/src/auth/auth.service.ts), 동시 10건 -> 1건 성공 [`auth.e2e-spec.ts`](order-api-nest/test/auth.e2e-spec.ts))로 해결했습니다.
- **PostgreSQL 3단 하이브리드 한글 검색 및 비동기 색인**: 커스텀 JS 2-gram([`bigram.ts`](order-api-nest/src/search/bigram.ts)) 가중치 `tsvector` GIN(이름 A > 카테고리 B > 설명 C), 3-gram `pg_trgm` GIN 오타 보정(`word_similarity >= 0.3`), 1글자 `text_pattern_ops` B-tree prefix 3단 구조로 검색합니다([`pg-search-engine.ts`](order-api-nest/src/search/pg-search-engine.ts)). 1만 상품 벤치마크(`order-api-nest/scripts/search-bench.ts`)에서 2어절 검색이 `Seq Scan 2.499ms`에서 `Bitmap Index Scan 0.163ms`로 단축됐습니다. 색인은 Outbox와 별개 파이프라인으로, FK 없는 `product_search`와 트리거로 쌓는 `search_dirty` 큐를 [`SearchIndexJob`](order-api-nest/src/leader/search-index.job.ts)이 `FOR UPDATE SKIP LOCKED` 60초 lease와 낙관적 `version` 조건으로 비동기 갱신합니다. 도로명주소 API 실패 시 58건 내장 주소 사전으로 자동 폴백합니다([`addresses.service.ts`](order-api-nest/src/addresses/addresses.service.ts)).
- **공통 ViewModel, AES-256-GCM 금고, 판매자 MCP, AI 작업 하네스**: 비즈니스 상태를 [`storefront-view-model.ts`](order-console-next/lib/storefront-view-model.ts)에 모아 3종 테마 간 코드 교차 참조를 [`design-guard.sh`](scripts/harness/design-guard.sh) 9개 규칙으로 차단합니다. 외부 API 비밀키 10종은 `AES-256-GCM`으로 암호화해 보관하고([`runtime-secrets.service.ts`](order-api-nest/src/admin/runtime-secrets.service.ts)), 판매자 MCP(`POST /mcp`, [`mcp.controller.ts`](order-api-nest/src/mcp/mcp.controller.ts))는 토큰 권한 분리, 분당 60회 제한, Fail-Closed 감사 로그, 구조화 JSON `{ untrustedFields, notice, data }` 반환([`untrusted.ts`](order-api-nest/src/mcp/untrusted.ts))을 적용했습니다. AI 에이전트 작업 규칙은 셸 훅(`scripts/harness/`)으로 강제했습니다.

---

## 테스트

단위 테스트, 백엔드 실제 DB E2E, 프론트엔드 Playwright E2E, 운영 모니터링 규칙을 3단계 스크립트로 검증합니다.

- **백엔드 핵심 통합/E2E (`order-api-nest/test/`)**:
  - 동시 주문 및 멱등키: [`checkout.e2e-spec.ts`](order-api-nest/test/checkout.e2e-spec.ts), [`catalog-admin-34.e2e-spec.ts`](order-api-nest/test/catalog-admin-34.e2e-spec.ts), [`coupons-reviews-35.e2e-spec.ts`](order-api-nest/test/coupons-reviews-35.e2e-spec.ts)
  - 다중 PG, 이행 상태 기계, 일일 대사: [`toss-payments.e2e-spec.ts`](order-api-nest/test/toss-payments.e2e-spec.ts), [`payments.e2e-spec.ts`](order-api-nest/test/payments.e2e-spec.ts), [`fulfillment-hardening.e2e-spec.ts`](order-api-nest/test/fulfillment-hardening.e2e-spec.ts), [`reconciliation.e2e-spec.ts`](order-api-nest/test/reconciliation.e2e-spec.ts)
  - RLS 격리, RTR 인증, 검색, MCP: [`rls.e2e-spec.ts`](order-api-nest/test/rls.e2e-spec.ts), [`auth.e2e-spec.ts`](order-api-nest/test/auth.e2e-spec.ts), [`search-engine-pg.e2e-spec.ts`](order-api-nest/test/search-engine-pg.e2e-spec.ts), [`mcp.e2e-spec.ts`](order-api-nest/test/mcp.e2e-spec.ts)
- **프론트엔드 E2E 및 스모크 (`order-console-next/`)**: `e2e/` (결제, 이행, 검색, 쿠폰, 3종 테마, 회원/비회원) 및 Blue/Green 슬롯 격리 스모크([`smoke/release.smoke.ts`](order-console-next/smoke/release.smoke.ts))
- **운영 및 정적 규칙**: Prometheus 14개 경보 규칙 테스트, 컨테이너 메모리 예산 가드(`1712MB <= 1792MB`), `/metrics` 17종 차단 검증, 디자인 가드 38케이스

```sh
# 1. 빠른 검사 (Prisma + Lint + Typecheck + 단위 테스트 + 정적 규칙 및 디자인 가드)
npm run verify:fast

# 2. 프로덕션 모니터링 규칙 검사 (Prometheus 경보 규칙 + Alertmanager + 메모리 예산 상한)
npm run test:rules

# 3. 전체 검증 (Fast 전체 + 백엔드 E2E + 프론트엔드 Playwright E2E + 결제 시뮬레이터)
npm run verify
```

---

## 로컬 실행 방법 (Quick Start)

```sh
# 1. 패키지 설치 및 개발 인프라 기동 (PostgreSQL 5433, Redis 6380, RustFS 9000)
npm ci
docker compose up -d

# 2. 환경변수 준비
cp order-api-nest/.env.example order-api-nest/.env
cp order-console-next/.env.example order-console-next/.env.local

# 3. DB 마이그레이션 및 시드 적재
cd order-api-nest
npx prisma migrate dev
npx prisma db seed
cd ..

# 4. 개발 서버 실행 (터미널 1: API 4000 / 터미널 2: Web 3000)
npm run dev:api
npm run dev:web
```

브라우저에서 `http://localhost:3000`으로 접속합니다.
- 테마별 로컬 확인: [`?design=editorial-atelier`](http://localhost:3000/shop?design=editorial-atelier) / [`?design=muji-hara`](http://localhost:3000/shop?design=muji-hara) / [`?design=zavanas-archive`](http://localhost:3000/shop?design=zavanas-archive)
- 관리자 로그인: [`http://localhost:3000/login`](http://localhost:3000/login) (`kim` / `1234`)

---

## 선택적 보조 서비스 및 인프라 확장 (`services/`, `deploy/`)

쇼핑몰 본체(`order-api-nest`, `order-console-next`)와 실서버 데모는 추가 사이드카 없이 `--profile app`만으로 단독 기동됩니다. 저장소 내부의 `services/`와 `deploy/terraform`, `deploy/k8s`는 상점 운영 기능 중 재사용 가능한 영역을 별도 독립 저장소(Go, Python) 및 선언형 인프라로 분리해 개발하고, 로컬 통합 환경(`docker compose --profile polyglot up`)에서 환경변수가 주입된 경우에만 연동되도록 격리한 선택 확장 모듈입니다. (`deploy/aws/`에는 이전 AWS EC2/RDS 프로비저닝 스크립트가 보관돼 있습니다.)

| 구분 | 모듈 및 독립 저장소 | 선택 연동 역할 (미설정 시 본체 단독 동작) |
| :--- | :--- | :--- |
| **Go 미들웨어 및 관측** | [`pgrelay`](https://github.com/seungwoo7050/pgrelay), [`idemguard`](https://github.com/seungwoo7050/idemguard), [`aigate`](https://github.com/seungwoo7050/aigate), [`rolltrace`](https://github.com/seungwoo7050/rolltrace) | PostgreSQL 아웃박스 웹훅 중계(`PGRELAY_URL`), RFC 8785 HTTP 멱등 리버스 프록시, 외부 LLM 서킷 브레이커 및 Single-Flight(`LLM_BASE_URL`), OTel RED 집계 및 카나리 SLO 평가(`ROLLTRACE_URL`) |
| **Python 검증 및 감시** | [`citeguard`](https://github.com/seungwoo7050/citeguard), [`ingestguard`](https://github.com/seungwoo7050/ingestguard), [`pulsebox`](https://github.com/seungwoo7050/pulsebox), [`opsguard`](https://github.com/seungwoo7050/opsguard), [`driftwatch`](https://github.com/seungwoo7050/driftwatch) | 약관 및 환불 규정 Hybrid RRF 질의(`CITEGUARD_URL`), 대량 상품 CSV 스트리밍 적재(`INGESTGUARD_URL`), 스택트레이스 지문 병합과 워치독(`PULSEBOX_URL`), 위험 DDL 및 인프라 정책 검증(`OPSGUARD_URL`), 외부 응답 변동 감시 |
| **선언형 인프라** | `deploy/terraform`, `deploy/k8s` | 단일 노드 구성을 다중 노드로 확장할 때 대비한 AWS 네트워크, 최소 권한 OIDC 모듈, Helm/Argo Rollouts 매니페스트 |

---

## 범위와 한계

- `SELECT ... FOR UPDATE` 비관적 잠금은 같은 상품이나 옵션에 결제가 동시에 몰릴 때 요청을 직렬화하므로 대기 시간이 늘어납니다. 초과 판매 0건과 가격, 쿠폰 복합 검증 일치를 처리량보다 우선한 선택입니다.
- Transactional Outbox는 워커 재시작이나 타임아웃 시 같은 이벤트를 다시 처리할 수 있으므로(At-least-once), 하위 수신 측(BullMQ 고유 `jobId`, 웹훅 수신기)에서 중복 처리를 걸러내야 합니다.
- 단일 Oracle Cloud VM 안에서 두 슬롯을 교대로 띄우는 Blue/Green 구조라 전환 시점에 메모리를 두 배로 쓰며, VM 호스트 자체가 재부팅될 때는 서비스가 멈춥니다.
- 동시 결제 부하 테스트(k6)와 PG 장애 주입 및 대사 시나리오는 로컬 시뮬레이터와 테스트 결제 키 기준으로 검증한 결과이며, 실제 상용 결제 대금이 오간 운영 트래픽은 아닙니다.
