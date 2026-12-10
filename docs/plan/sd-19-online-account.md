# SD-19 — Tài khoản và lưu trữ dữ liệu người chơi online

Trang này là bản thiết kế để triển khai: đăng nhập, hồ sơ, ví, kho đồ, bộ đồ và mọi thao tác kinh tế chạy trên backend. Mô hình giống một web app: **Godot là frontend (FE) chỉ lo giao diện, một dự án backend (BE) riêng giữ và xử lý toàn bộ dữ liệu**. Khi bắt đầu một task OA, làm đúng phạm vi và tiêu chí nghiệm thu của task đó. Khi một quyết định ở [mục 4](#4-quyết-định) đổi, sửa trang này trước rồi mới sửa mã.

Trang này thay phần lưu trữ của [P5 · Hồ sơ và kho đồ theo tài khoản](sd-11-equipment.md#p5--hồ-sơ-và-kho-đồ-theo-tài-khoản), [P7 · Ví, giao dịch và thưởng](sd-11-equipment.md#p7--ví-giao-dịch-và-thưởng) và quyết định E4 của SD-11. Phần trải nghiệm tiền tệ và giá ở P7 vẫn là nguồn chính. Cách hai bản Gunny tham khảo làm phần này ở [mục 14](#14-bài-học-từ-ddtank41-và-gunny-online).

Phụ thuộc: [SD-06 — PvP bằng mã phòng](sd-06-room-pvp.md) cho phần trận (OA-5). OA-0 đến OA-4 làm được trước SD-06.

## 1. Mục tiêu và phạm vi

**Mục tiêu.** Người chơi mở game, vào online bằng tài khoản khách hoặc tài khoản đã liên kết, thấy đúng ví, kho, đồ xếp chồng, cấp và bộ đồ của mình trên bất kỳ máy nào. Mọi thay đổi (mua, mặc, cường hóa, mở hòm, thưởng trận) do backend quyết định và ghi bền, không mất, không cộng trùng, không gian lận được bằng cách sửa client.

| Trong phạm vi | Ngoài phạm vi (task khác) |
| --- | --- |
| Tài khoản khách, phiên đăng nhập, liên kết tài khoản (OA-6) | Nạp tiền thật, cổng thanh toán |
| Hồ sơ, ví, kho, đồ xếp chồng, bộ đồ, XP | Giao dịch giữa người chơi, đấu giá, thư |
| Mọi thao tác Sảnh hiện có: Cửa hàng, Xưởng, Hòm, Rương, mặc đồ | Bạn bè, chat, xếp hạng, ghép trận |
| Khóa bộ đồ khi vào trận và cấp thưởng sau trận (OA-5, sau SD-06) | Luật trận và đồng bộ trận (SD-06) |
| Công cụ quản trị phía máy chủ, sao lưu, đối soát | Bản điện thoại |

**Giữ nguyên bản local.** Chế độ offline vẫn dùng `user://profile.json` và bảng Admin như hiện nay. Hồ sơ local **không bao giờ** được tải lên tài khoản online, vì bảng Admin cho phép đặt số dư tùy ý.

## 2. Hiện trạng mã (2026-12-10)

Hồ sơ là một tệp JSON. [profile.gd](../../equipment/profile.gd) đọc, nâng phiên bản (`schema_version` 3) và ghi tệp. Mọi thay đổi đi qua `Profile.update(change: Callable)`: đọc bản mới nhất, gọi `change(profile)`, nếu trả `OK` thì ghi tệp tạm rồi thay tệp chính, giữ `.bak`.

### 2.1 Các trường của hồ sơ

| Trường | Ý nghĩa | Online |
| --- | --- | --- |
| `schema_version`, `active_loadout_id` | Phiên bản và bộ đang dùng | Giữ trong tài liệu trạng thái |
| `items[]` | Món sở hữu: `instance_id` UUID, `item_id`, tùy chọn `expires_at`, `enhance_xp`, `enhance_level`, `composition` | Giữ |
| `loadouts[]` | Bộ đồ: `id`, `slots` (ô → `instance_id`), `frame`, `set_overlay` | Giữ |
| `wallet` | `gold`, `premium`, `bound` | Giữ |
| `glass_shards` | Mảnh kính | Giữ |
| `stones{}` | Đồ xếp chồng: đá, bùa, hòm, rương, chìa (`item_id` → số lượng) | Giữ |
| `xp` | Kinh nghiệm cộng dồn, cấp tính từ XP | Giữ |
| `box_pity` | Bộ đếm bảo hiểm Hòm may mắn | Giữ |
| `fortune` | Vòng Rương Thần Tài đang quay | Giữ |
| `ledger[]` | Sổ giao dịch, đồng thời là nơi tra biên nhận chống trùng | **Tách ra bảng** `ledger_entries` và `operation_receipts` |
| `admin_stats` | Chỉ số cộng thêm từ bảng Admin | **Bỏ** khi online |
| `reduced_motion` | Cài đặt hiển thị | **Để local**, không lên máy chủ |
| `outfits_granted`, `basic_weapons_granted` | Cờ nâng phiên bản | Không cần, tài khoản online tạo mới |

### 2.2 Các thao tác ghi hồ sơ

Mỗi hàm công khai dưới đây gọi `Profile.update` với một hàm thuần `_xxx(profile, …)`. Hàm thuần là phần dùng lại được trên máy chủ.

| Thao tác | Hàm công khai → hàm thuần | Ngẫu nhiên | Giờ | Chống trùng hiện có |
| --- | --- | --- | --- | --- |
| Lưu bộ đồ | `Profile.save_loadout` → `_set_loadout` | — | — | — |
| Mua giỏ Cửa hàng | `Shop.buy` → `_buy` | — | `Shop.now()`, ngày theo múi giờ máy | So `quoted` |
| Mua đạo cụ trận | `Economy.buy_battle_items` → `_buy_battle_items` | — | máy | — |
| Mua bùa | `Economy.buy_charm` → `_buy_charm` | — | máy | — |
| Rèn, mua, gia hạn | `Economy.transact` → `_transact` | — | máy | — |
| Hợp thành, Dung luyện | `Economy.use_stone` → `_use_stone` | `randf()` | máy | `receipt` trong ledger |
| Cường hóa | `Economy.enhance` → `_enhance` | `randf()` | máy | `receipt` trong ledger |
| Di chuyển cấp | `Economy.transfer` → `_transfer` | — | máy | `receipt` |
| Mở Hòm may mắn | `LootBox.open` → `_open` | `randf()` × số hòm | máy | `receipt` |
| Rương Thần Tài | `FortuneChest.open/spin/close` → `_open/_spin/_close` | `randi()`, `randf()` | máy | `receipt` |
| Thưởng trận | `Economy.reward_duel` → `_reward_duel` (gọi từ `battle/arena.gd`) | `match_id.hash()` | máy | `match_id` |
| XP trận | `Economy.grant_duel_xp` → `_grant_duel_xp` (gọi từ `battle/arena.gd`) | — | máy | `match_id` |
| Bảng Admin | `admin_tools.gd` (8 hàm) | — | máy | — |
| Cài đặt | `Profile.save_reduced_motion` | — | — | — |

### 2.3 Những gì không dùng được khi online

1. Client tự tung ngẫu nhiên, tự tính giá và tự cộng thưởng. Sửa client là đổi được kết quả.
2. Giờ và ngày lấy từ máy người chơi (`Time.get_unix_time_from_system`, `Shop._bias` theo múi giờ máy). Giờ quyết định cửa hàng đổi ngày và món hết hạn.
3. `ledger` nằm trong hồ sơ và tăng mãi. Chống trùng phải quét cả mảng.
4. Thưởng trận do client gọi sau trận local. Online, kết quả trận do máy chủ công bố.


## 3. Nguyên tắc

1. **Godot chỉ là FE.** Client vẽ màn, chạy hoạt ảnh, gọi API và hiển thị kết quả. Client không giữ khóa DB, không quyết định giá, tỉ lệ, phần thưởng hay số dư.
2. **BE quyết định.** Client chỉ gửi ý định: thao tác, ID món, lựa chọn, `Idempotency-Key`. BE tra giá và tỉ lệ trong danh mục của BE, tung ngẫu nhiên bằng RNG mật mã, dùng giờ máy chủ, rồi ghi. Client không bao giờ gửi số dư, kết quả ngẫu nhiên hay số lượng đã tính sẵn.
3. **Mỗi thao tác ghi ngay trong một transaction.** Đọc trạng thái, áp luật, ghi trạng thái, ghi sổ, ghi biên nhận: thành công cả hoặc không gì cả. Không giữ trạng thái trong RAM rồi lưu định kỳ.
4. **Gửi lại không trùng.** Mỗi yêu cầu ghi có `Idempotency-Key` (UUID do client sinh cho mỗi lần bấm). Gửi lại cùng khóa và cùng nội dung nhận lại kết quả cũ. Cùng khóa khác nội dung bị từ chối.
5. **Luật kinh tế có hai bản, khóa bằng ca kiểm thử chung.** Bản GDScript ở client dùng để xem trước (giá, lý do khóa nút, tỉ lệ). Bản TypeScript ở BE là bản quyết định. Ca kiểm thử xuất từ GDScript (đầu vào, `now`, `roll` cố định → kết quả) phải chạy đạt ở BE. Lệch thì BE thắng, client hiển thị trạng thái BE trả về.
6. **Danh mục có phiên bản.** `equipment/catalog.json` là nguồn gốc, sửa trong repo game (gắn với quy trình duyệt hình). BE giữ một bản đồng bộ ghim theo SHA-256. Client gửi phiên bản trong mỗi yêu cầu; lệch thì phải cập nhật.
7. **Tách hai chế độ.** Bản offline vẫn dùng `user://profile.json` và bảng Admin. Hồ sơ local **không bao giờ** được tải lên tài khoản online, vì bảng Admin đặt được số dư tùy ý.

## 4. Quyết định

| Mã | Câu hỏi | Quyết định hoặc đề xuất | Lý do |
| --- | --- | --- | --- |
| D1 | Kiến trúc | **Đã chốt 2026-12-10.** Godot là FE. BE là **repo riêng** viết bằng TypeScript, giữ tầng dữ liệu và luật kinh tế. | Người dùng chọn mô hình FE/BE như web. Hệ sinh thái Node có driver DB, JWT, OAuth, giới hạn tần suất, log và kiểm thử ổn định; Godot làm máy chủ thì phải tự làm phần lớn. |
| D2 | Database | **Đã chốt 2026-12-10.** MongoDB, chạy **replica set** (máy local: replica set một nút). | Người dùng chọn vì dự án đang sửa nhiều. Mỗi tài khoản một tài liệu `player_states` có `revision`. Transaction nhiều tài liệu bắt buộc replica set. |
| D3 | Framework BE | **Đã chốt 2026-12-10.** NestJS 10 với adapter Express. Mongoose cho collection nhỏ, ít đổi (`accounts`, `credentials`, `sessions`, `matches`, `admin_audit`). Với `player_states`, `receipts`, `ledger` dùng collection trực tiếp (`connection.collection(...)`) hoặc Mongoose `lean()` + `updateOne`, luôn truyền `session` và lọc theo `revision`; **không dùng `doc.save()`** (`__v` của Mongoose chỉ khóa mảng, không thay `revision`). Kiểm thử bằng `@nestjs/testing` + `mongodb-memory-server` chế độ `MongoMemoryReplSet`. Đổi sang adapter Fastify chỉ khi đo thấy framework là chỗ chậm. | Người dùng đã quen NestJS + Mongoose + `@nestjs/platform-ws`. Thời gian mỗi thao tác chủ yếu nằm ở transaction MongoDB, framework dưới 1 ms. Module, guard, pipe, interceptor, exception filter khớp các phần auth, `Idempotency-Key`, kiểm tham số và bảng mã lỗi. |
| D4 | Giao thức | **Đề xuất:** REST/JSON qua HTTPS cho mọi thao tác dữ liệu. WebSocket chỉ cho tin chủ động (đăng nhập nơi khác, thưởng sau trận), phòng chờ và trận. Game web và API cùng tên miền (`/api`) để khỏi cấu hình CORS. | Thao tác Sảnh là yêu cầu–phản hồi, hợp REST. Godot có `HTTPRequest`, bản web dùng `fetch` của trình duyệt. |
| D5 | Đăng nhập bản đầu | **Đề xuất:** tài khoản khách do BE cấp, access token JWT 15 phút + refresh token 30 ngày (xoay vòng, DB chỉ lưu SHA-256). Liên kết email/Google ở OA-6. Không tự lưu mật khẩu. | Không phụ thuộc dịch vụ ngoài khi thử nội bộ. Khởi động lại BE không đá người chơi, khác gunny-online giữ phiên trong RAM. |
| D6 | Đăng nhập cùng tài khoản ở hai nơi | **Đề xuất:** một phiên hoạt động. Phiên mới đổi `active_session_id` của tài khoản; yêu cầu mang phiên cũ nhận `session_replaced`. | Cả DDTank41 và gunny-online đều đá phiên cũ. Tránh hai máy cùng thao tác. |
| D7 | Ngày của cửa hàng | **Đề xuất:** giờ Việt Nam cố định (UTC+7) do BE tính, không theo máy người chơi. | Mọi người thấy cùng hàng trong ngày. |
| D8 | Trận PvP chạy ở đâu | **Mở, chốt ở SD-06.** (a) BE viết lại `match_rules.gd` bằng TypeScript, hoặc (b) BE kèm một tiến trình Godot headless chỉ để tính trận, do BE điều khiển. Cả hai đều thuộc phía BE; client vẫn chỉ là FE. **Dù chọn cách nào, trận luôn chạy ở tiến trình riêng, không chung tiến trình API** (Node một luồng; mô phỏng nhiều trận sẽ làm chậm mọi thao tác Sảnh). | Luật trận 1.292 dòng cùng địa hình bị phá. Theo SD-06 client diễn hoạt rồi khớp theo kết quả máy chủ, nên (a) chấp nhận được lệch số thực nhỏ. |
| D9 | Nơi chạy | **Đề xuất:** một VPS: Caddy (TLS, phục vụ bản web, chuyển `/api` và `/ws` vào BE) + BE (Node, systemd hoặc Docker) + MongoDB. Hoặc MongoDB Atlas (bản M0 miễn phí là replica set sẵn) khi không muốn tự chạy DB. | Rẻ, ít thành phần, giống cách gunny-online triển khai. |

Khi chốt một dòng, ghi **Đã chốt** kèm ngày.

## 5. Kiến trúc

```
┌──────────── Godot client (FE: web / PC) ────────────┐
│ UI Sảnh, Túi, Cửa hàng, Xưởng, Hòm, Rương            │
│   │ đọc state, gọi thao tác                          │
│ ProfileStore ── LocalStore  (user://profile.json)    │
│        └──── OnlineStore ── ApiClient (HTTPRequest)  │
│                         └── PushClient (WebSocket)   │
└──────────────────────────┬──────────────────────────┘
                           │ https://game.<miền>/api  ·  wss://game.<miền>/ws
                     ┌─────▼─────┐
                     │  Caddy    │ TLS, bản web tĩnh, chuyển /api /ws
                     └─────┬─────┘
┌──────────────────────────▼──────────────────────────┐
│ Repo BE riêng: skyline-duel-backend (TypeScript)     │
│  auth     khách, JWT, refresh, phiên                 │
│  player   GET /me, đổi tên, lưu bộ đồ                │
│  economy  cửa hàng, xưởng, hòm, rương                │
│  rules/   luật thuần (chép từ GDScript, không I/O)   │
│  catalog/ catalog.json ghim theo SHA-256             │
│  match    khóa bộ đồ, thưởng (OA-5)                  │
│  admin    CLI quản trị có nhật ký                    │
└──────────────────────────┬──────────────────────────┘
                     ┌─────▼─────┐
                     │ MongoDB   │ replica set
                     └───────────┘
```

### 5.1 Cấu trúc repo BE (đề xuất)

```
skyline-duel-backend/
  src/
    main.ts, app.module.ts, config/
    common/        AuthGuard, IdempotencyInterceptor, ErrorFilter (mã lỗi mục 7.4),
                   ValidationPipe, DTO dùng chung
    infra/
      db/          MongooseModule, withTransaction, indexes.ts
      rate-limit/  RateLimiter: bản RAM, sau thay Redis
      push/        PushBus: bản RAM, sau thay Redis pub/sub
    modules/
      auth/        guest, refresh, logout
      player/      me, rename, loadout
      economy/     controller shop, forge, boxes, chest
      ops/         OperationService.run(): biên nhận + transaction + sổ (mục 8)
      match/       khóa bộ đồ, thưởng (OA-5)
      gateway/     WebSocket tin chủ động (@nestjs/platform-ws)
      admin/       lệnh CLI dùng chung DI
    rules/         economy.ts, shop.ts, loot_box.ts, fortune_chest.ts,
                   forge_stones.ts, character_level.ts, profile.ts (thuần, không phụ thuộc NestJS)
    catalog/       catalog.json (bản ghim), SOURCE, catalog.service.ts (đọc, băm)
  test/
    vectors/       ca kiểm thử chung, xuất từ repo game
    rules.vectors.test.ts, ops.integration.test.ts
  scripts/
    sync-shared.ts chép catalog.json + vectors từ repo game theo commit
  docker-compose.yml  MongoDB replica set một nút cho máy local
  .env.example
```

Mỗi tệp trong `rules/` ứng với một tệp GDScript cùng tên trong `equipment/`. Hàm thuần nhận `(state, args, now, roll)` và trả `{ok, error, result, changes}`, giống hàm `_xxx(profile, …)` hiện có. `rules/` không import NestJS hay Mongoose để chạy được trong kiểm thử ca chung và trong worker trận sau này.

`RateLimiter` và `PushBus` là giao diện. Bản đầu giữ trong RAM của một tiến trình; khi chạy nhiều tiến trình API thì thay bằng Redis mà không sửa module dùng chúng ([12.1](#121-quy-mô-theo-số-người-chơi-online)).

### 5.2 Thay đổi trong repo game

| Tệp dự kiến | Vai trò |
| --- | --- |
| `equipment/operations.gd` | Bảng thao tác: kiểm tham số, gọi hàm thuần, mã lỗi ổn định. Dùng cho bản local và để xuất ca kiểm thử |
| `equipment/profile_store.gd` | Giao diện chung, `LocalStore` bọc mã hiện tại, `OnlineStore` gọi BE |
| `net/api_client.gd` | Autoload: base URL, token, gửi yêu cầu, thử lại cùng `Idempotency-Key` |
| `net/push_client.gd` | Nhận tin chủ động qua WebSocket (OA-5) |
| `tools/export_vectors.gd` | Chạy hàm thuần với đầu vào cố định, ghi `tests/vectors/*.json` |
| `tests/vectors/*.json` | Ca kiểm thử chung, BE chép sang bằng `sync-shared` |

## 6. Mô hình dữ liệu (MongoDB)

Dùng UUID dạng chuỗi làm `_id` cho tài khoản và món để khớp `instance_id` hiện có. Số tiền là số nguyên, kiểm `0..1_000_000_000`. Thời gian là `Date` UTC.

| Collection | Tài liệu mẫu | Index |
| --- | --- | --- |
| `accounts` | `{_id, display_name, created_at, banned_at?, active_session_id}` | `_id` |
| `credentials` | `{_id, account_id, kind: "guest" \| "oauth", issuer?, subject?, created_at}` | unique `(issuer, subject)` khi `kind = oauth` (partial) |
| `sessions` | `{_id: session_id, account_id, refresh_hash, family_id, expires_at, revoked_at?}` | unique `refresh_hash`; TTL theo `expires_at` |
| `player_states` | `{_id: account_id, revision, schema_version, catalog_version, doc, updated_at}` | `_id` |
| `ledger` | `{_id, account_id, op, key?, match_id?, currency?, delta, balance_after?, items?, roll?, at}` | `(account_id, at desc)` |
| `receipts` | `{_id: {account_id, key}, op, payload_hash, result, revision, at}` | `_id` (unique sẵn); TTL **7 ngày** theo `at` (thử lại do mất phản hồi chỉ trong vài phút) |
| `reward_claims` | `{_id: {match_id, account_id, reward_type}, ledger_id, at}` | `_id` |
| `matches` | `{_id: match_id, catalog_version, rules_version, config, result?, started_at, finished_at?}` | `_id` |
| `admin_audit` | `{_id, actor, account_id?, action, before, after, reason, at}` | `(account_id, at desc)` |

**`player_states.doc`** có đúng các trường "Giữ" ở [2.1](#21-các-trường-của-hồ-sơ): `items[]` (mỗi món một bản ghi có `instance_id`, cấp cường hóa, hạn), `loadouts[]`, `wallet`, `glass_shards`, `stones`, `xp`, `box_pity`, `fortune`. Thêm trường thì tăng `schema_version` và viết hàm nâng phiên bản ở `rules/profile.ts` (song song `Profile._upgrade`). BE nâng khi đọc và lưu ở lần ghi kế tiếp. MongoDB không có lược đồ cố định nhưng tài liệu cũ vẫn mang cấu trúc cũ, nên bước nâng phiên bản là bắt buộc.

**Kiểm tra trước khi ghi** (thiếu thì hủy transaction, trả `server_error` và ghi log, vì đây là lỗi luật): mọi số dư và số lượng trong khoảng cho phép; mọi `item_id` có trong danh mục; `instance_id` không trùng; bộ đồ chỉ trỏ tới món còn sở hữu. Thêm `$jsonSchema` nhẹ cho `player_states` (kiểu của `revision`, `doc.wallet.*` là số nguyên không âm) làm lớp bảo vệ thứ hai.

**Ghi.** Mọi thao tác ghi dùng `writeConcern: majority` và `readConcern: snapshot` trong transaction.

**Đối soát.** Với mỗi tài khoản và loại tiền, `doc.wallet` phải bằng tổng `delta` trong `ledger` (dòng mở tài khoản ghi số dư khởi đầu). Chạy bằng aggregation mỗi ngày.

**Giữ sổ.** Bản đầu giữ toàn bộ `ledger`. Khi sổ lớn (mức 10.000 CCU, [12.1](#121-quy-mô-theo-số-người-chơi-online)), giữ 90 ngày gần nhất trong MongoDB, chuyển phần cũ ra tệp nén ở object storage, và lưu số dư chốt theo ngày để đối soát không cần đọc lại sổ cũ.

## 7. API

### 7.1 Quy ước

- Gốc `https://game.<miền>/api/v1`. JSON UTF-8. Header `Authorization: Bearer <access>` cho mọi đường trừ `/auth/*`.
- Header `X-Client-Version` và `X-Catalog-Version` trên mọi yêu cầu. Lệch thì trả `426` với `update_required`.
- Yêu cầu ghi bắt buộc `Idempotency-Key: <uuid>`.
- Phản hồi thành công: `200 {"result": {…}, "revision": 42, "state": {…}, "changes": {…}}`.
  - `state` là toàn bộ `doc` sau thao tác. **Bản đầu luôn gửi `state`.**
  - `changes` chỉ gồm phần bị đổi: `wallet`, `glass_shards`, `xp`, `stones` (khóa bị đổi), `items_upserted[]`, `items_removed[]`, `loadouts`, `box_pity`, `fortune`. BE luôn gửi `changes` từ đầu. Client làm cả hai đường từ OA-3: có `state` thì thay; chỉ có `changes` và `revision` đúng bằng bản đang giữ + 1 thì gộp; lệch `revision` thì gọi `GET /me`.
  - Khi tải lên (mức 10.000 CCU), BE thôi gửi `state` ở thao tác ghi mà không phải sửa client.
  - Client thay bản đang giữ khi `revision` lớn hơn.
- Phản hồi lỗi: `{"error": "insufficient_funds", "detail": "bound", "revision": 41}` với mã HTTP ở [7.4](#74-mã-lỗi).

### 7.2 Đăng nhập

| Đường | Thân | Trả | Ghi chú |
| --- | --- | --- | --- |
| `POST /auth/guest` | `{}` | `{account, access, refresh, server_time, revision, state}` | Tạo `accounts`, `credentials` (khách), `player_states` từ gói khởi đầu, dòng sổ mở tài khoản, phiên mới. Làm trong một transaction |
| `POST /auth/refresh` | `{refresh}` | `{access, refresh}` | Xoay vòng: refresh cũ hết hiệu lực. Dùng lại refresh đã xoay thì thu hồi cả họ phiên (`family_id`) |
| `POST /auth/logout` | `{refresh}` | `204` | Thu hồi phiên |

Access JWT chứa `sub` (account_id), `sid` (session_id), `exp`. Ký HS256 bằng bí mật trong biến môi trường. Mỗi yêu cầu kiểm `sid` còn bằng `accounts.active_session_id` (D6).

Client lưu `refresh` ở `user://online_session.json` (bản web nằm trong IndexedDB), giữ `access` trong bộ nhớ. Dùng `server_time` tính độ lệch đồng hồ để hiển thị đếm ngược cửa hàng và hạn món.

### 7.3 Thao tác dữ liệu

Cột "Hàm thuần" là hàm GDScript hiện có; BE có hàm cùng tên trong `rules/`. BE tự truyền `now` và `roll`.

| Đường | Thân | Hàm thuần | Ghi chú |
| --- | --- | --- | --- |
| `GET /me` | — | — | `{account, server_time, revision, state, catalog_version}` |
| `POST /me/name` | `{display_name}` | mới | 1–24 ký tự, lọc ký tự điều khiển |
| `PUT /loadouts/active` | `{draft, expected_revision}` | `Profile._set_loadout` | Lệch `revision` trả `stale_revision` kèm `state` |
| `GET /shop` | — | `Shop.items`, `featured` | Hàng trong ngày theo D7 và giờ xoay tiếp theo |
| `POST /shop/buy` | `{cart, quoted}` | `Shop._buy` | `quoted` lệch giá BE trả `price_changed` |
| `POST /shop/battle-items` | `{count}` | `Economy._buy_battle_items` | |
| `POST /shop/charm` | `{charm_id}` | `Economy._buy_charm` | |
| `POST /forge/transact` | `{action: craft\|buy\|renew, item_id}` | `Economy._transact` | |
| `POST /forge/stone` | `{action: compose\|merge, target_id, stone_id, lucky}` | `Economy._use_stone` | Ngẫu nhiên ở BE |
| `POST /forge/enhance` | `{target_id, request}` | `Economy._enhance` | Ngẫu nhiên ở BE |
| `POST /forge/transfer` | `{a, b}` | `Economy._transfer` | |
| `POST /boxes/open` | `{box_id, amount}` | `LootBox._open` | `amount` 1–10 |
| `POST /chest/open` | `{chest_id}` | `FortuneChest._open` | Seed vòng ở BE |
| `POST /chest/spin` | `{}` | `FortuneChest._spin` | |
| `POST /chest/close` | `{}` | `FortuneChest._close` | |

Không có đường cho thưởng trận, XP trận hay quản trị. Thưởng do BE cấp từ kết quả trận chính thức (OA-5). Quản trị chạy bằng CLI phía máy chủ (OA-7).

### 7.4 Mã lỗi

| HTTP | Mã | Khi nào | Client làm gì |
| --- | --- | --- | --- |
| 426 | `update_required` | Lệch phiên bản client hoặc danh mục | Báo cập nhật, chặn online |
| 401 | `token_expired` | Access hết hạn | Gọi `/auth/refresh` rồi gửi lại cùng `Idempotency-Key` |
| 401 | `invalid_session` | Refresh sai hoặc đã thu hồi | Xóa phiên, hỏi tạo khách mới (cảnh báo mất tài khoản cũ) |
| 401 | `session_replaced` | Đăng nhập nơi khác | Báo, về màn chọn chế độ |
| 403 | `banned` | Tài khoản bị khóa | Báo |
| 400 | `bad_request` | Thiếu trường, sai kiểu, thiếu `Idempotency-Key` | Lỗi lập trình, ghi log |
| 409 | `request_reused` | Cùng khóa, khác nội dung | Lỗi lập trình, ghi log |
| 409 | `stale_revision` | Lưu từ bản cũ | Nhận `state` mới, giữ bản nháp để áp lại |
| 409 | `price_changed` | `quoted` không khớp | Làm mới giá, hỏi lại người chơi |
| 422 | `insufficient_funds` | Thiếu tiền (`detail` là loại tiền) | Hiện đúng câu như bản local |
| 422 | `not_owned`, `not_allowed`, `limit_reached` | Ứng với các chuỗi `problem()` hiện có | Hiện đúng câu như bản local |
| 429 | `rate_limited` | Vượt tần suất | Chờ `Retry-After` rồi thử lại |
| 500/503 | `server_error` | Lỗi DB hoặc không lường | Thử lại cùng `Idempotency-Key`, tối đa 3 lần |

Các hàm `*_problem()` hiện trả chuỗi tiếng Việt. OA-1 thêm mã lỗi ổn định đi kèm chuỗi, và BE dùng cùng bộ mã.

## 8. Xử lý một thao tác ghi trong BE

```ts
async function runOperation(accountId, op, key, args) {
  validateArgs(op, args)                           // sai: 400 bad_request
  rateLimit(accountId)                             // vượt: 429
  const hash = sha256(canonicalJson({ op, args }))
  return withTransaction(async (s) => {            // tự thử lại TransientTransactionError
    const r = await receipts.findOne({ _id: { account_id: accountId, key } }, { session: s })
    if (r) return r.payload_hash.equals(hash) ? replay(r) : fail(409, 'request_reused')
    const st = await playerStates.findOne({ _id: accountId }, { session: s })
    const doc = upgrade(st.doc)
    const now = serverNow()
    const roll = cryptoRolls(op, args)             // crypto.randomInt / randomBytes
    const out = rules[op](doc, args, now, roll)    // hàm thuần
    if (!out.ok) return abort(out.error)           // lỗi nghiệp vụ: không ghi gì
    assertInvariants(doc)                          // hỏng: abort, 500, log
    const upd = await playerStates.updateOne(
      { _id: accountId, revision: st.revision },
      { $set: { doc, updated_at: now }, $inc: { revision: 1 } }, { session: s })
    if (upd.matchedCount !== 1) throw new TransientConflict()
    await ledger.insertMany(out.ledger.map(e => ({ ...e, account_id: accountId, op, key, roll, at: now })), { session: s })
    await receipts.insertOne({ _id: { account_id: accountId, key }, op, payload_hash: hash,
                               result: out.result, revision: st.revision + 1, at: now }, { session: s })
    return { result: out.result, revision: st.revision + 1, state: doc }
  }, { readConcern: 'snapshot', writeConcern: { w: 'majority' } })
}
```

- Hai yêu cầu cùng tài khoản chạy song song: transaction thứ hai gặp xung đột ghi trên cùng tài liệu `player_states` hoặc lệch `revision`, tự thử lại, đọc trạng thái mới và kiểm tra lại số dư. Tối đa 3 lần rồi trả `server_error`.
- Hai yêu cầu cùng `Idempotency-Key` chạy song song: `insertOne` biên nhận thứ hai vi phạm unique `_id`, transaction đó hủy và lần thử lại trả biên nhận đã có.
- Lỗi nghiệp vụ không ghi biên nhận. Client sinh khóa mới cho mỗi lần bấm và chỉ dùng lại khóa khi thử lại do mất phản hồi.
- Mất kết nối sau khi BE đã ghi: client gửi lại cùng khóa và nhận đúng kết quả cũ, kể cả kết quả ngẫu nhiên.

**Sửa hàm thuần GDScript để nhận `now` và `roll` từ ngoài (OA-1).** Hiện một số hàm gọi `Time.get_unix_time_from_system()` hoặc `randf()` bên trong (ví dụ `Economy._record`, `_buy_charm`, `_enhance`, `LootBox._open`, `FortuneChest._open/_spin`). Chuyển các lời gọi này lên hàm công khai và truyền vào. Hàm thuần không đọc tệp, không đọc giờ, không tự sinh số ngẫu nhiên. Đây là điều kiện để xuất ca kiểm thử tất định.

**Thay chỗ tra biên nhận ở bản local.** `Economy.stone_receipt`, `_duel_receipt` và tương tự đang quét `profile.ledger`. Gói lại sau giao diện `Receipts` để hàm thuần không phụ thuộc chỗ lưu. BE dùng collection `receipts`.

## 9. Bảo mật

- Chỉ nhận HTTPS và `wss` qua Caddy. BE chỉ nghe `127.0.0.1`. Không dùng TCP thô (gunny-online gửi mật khẩu qua TCP không mã hóa).
- Refresh token là 32 byte ngẫu nhiên, DB chỉ lưu SHA-256. Không ghi token vào log. Bí mật JWT, chuỗi kết nối MongoDB đọc từ biến môi trường; `.env` không commit.
- Giới hạn: `/auth/guest` 5 lần mỗi phút mỗi IP, `/auth/refresh` 30 lần mỗi phút mỗi phiên, thao tác ghi 20 lần mỗi 10 giây mỗi tài khoản, thân yêu cầu tối đa 64 KB.
- MongoDB bật xác thực, người dùng ứng dụng chỉ có quyền đọc ghi DB của game. Không mở cổng MongoDB ra ngoài.
- Màn chọn chế độ có "Chơi online" và "Chơi offline". Lần đầu vào online hiện cảnh báo một lần: xóa dữ liệu trình duyệt sẽ mất tài khoản khách cho tới khi liên kết. Cài đặt có "Đăng xuất" (có xác nhận) và về sau "Liên kết tài khoản".

## 10. Thay đổi phía client

1. **`ProfileStore`.** UI không gọi `Profile.load_profile()` hay `Shop.buy()` trực tiếp mà gọi qua store. `LocalStore` bọc mã hiện tại. `OnlineStore` gọi `ApiClient`, trả kết quả bất đồng bộ (`await` signal).
2. **Chờ phản hồi.** Nút thao tác chuyển sang trạng thái chờ khi gửi, khóa bấm lặp, mở lại khi có phản hồi. Hết 10 giây thì thử lại cùng `Idempotency-Key`, tối đa 3 lần, rồi báo lỗi mạng. Các màn cần sửa: Túi (`ui/equipment.gd` và panel liên quan), Cửa hàng (`ui/shop_panel.gd`), Xưởng (`ui/forge_panel.gd`), màn Hòm và Rương. Tra [bảng Màn hiện hành](../workflow/ui-refactor.md#màn-hiện-hành) trước khi sửa.
3. **Xem trước vẫn chạy local** trên `state` đang giữ. Kết quả chính thức luôn lấy từ phản hồi.
4. **Hoạt ảnh kết quả.** Cường hóa, mở hòm, quay rương chạy vòng chờ khi bấm và dừng đúng ô theo kết quả BE.
5. **Ẩn khi online:** bảng Admin, nút Admin ở Sảnh, Nạp Xu mô phỏng.
6. **Trận local vẫn thưởng local.** Ở chế độ online, `battle/arena.gd` không gọi `Economy.reward_duel` hay `grant_duel_xp`.

## 11. Trận online (OA-5, sau SD-06)

Phần này áp dụng cho cả hai lựa chọn của D8.

1. Bấm Sẵn sàng: BE ghi `revision` hồ sơ lúc đó.
2. Bắt đầu trận: trong một transaction, đọc `player_states` của các ghế, kiểm tra sở hữu và hạn theo giờ máy chủ, tính chỉ số (bản TS của `Economy.weapon_combat` và các hàm liên quan), ghi `matches` với `config` đã khóa. Đổi đồ sau thời điểm này chỉ áp cho trận sau.
3. Trận chạy theo SD-06 từ `matches.config`. Nối lại dùng cấu hình đã lưu.
4. Kết thúc: **ghi `matches.result` xuống DB trước**, rồi với mỗi ghế chạy một transaction: chèn `reward_claims` (trùng thì bỏ qua), áp `_reward_duel` và `_grant_duel_xp`, ghi sổ, tăng `revision`, gửi tin chủ động `state` qua WebSocket. Một tác vụ nền quét trận đã có `result` mà thiếu `reward_claims` để cấp bù sau khi BE khởi động lại.
5. Bốc thăm ba thẻ: BE quyết định nội dung thẻ lúc trận kết thúc. Client chỉ gửi chỉ số thẻ đã chọn (`POST /matches/{id}/pick-card`, có `Idempotency-Key`).

## 12. Quản trị, vận hành và sao lưu (OA-7)

- **Quản trị:** `npm run admin -- grant <account_id> gold 1000 --reason "bù lỗi #12"` chạy trên máy chủ. Mỗi lệnh đi qua `runOperation` (op `admin.*`), ghi `ledger` và `admin_audit`. Không có quản trị qua client. Về sau có thể làm trang quản trị riêng, đăng nhập bằng tài khoản quản trị, kiểm Origin như gunny-online.
- **Sao lưu:** `mongodump` mỗi đêm, giữ 14 bản, chép ra ngoài VPS. Thử khôi phục vào DB phụ mỗi tháng. Dùng Atlas thì bật backup liên tục của gói tương ứng.
- **Đổi cấu trúc:** index tạo bằng `src/db/indexes.ts` khi khởi động. Đổi cấu trúc `doc` bằng nâng `schema_version` trong `rules/profile.ts`, không sửa hàng loạt trong DB.
- **Theo dõi:** log JSON mỗi yêu cầu (account, đường, thời gian, mã lỗi). Theo dõi p95, số lần thử lại transaction, lỗi DB.
- **Đối soát hằng ngày:** aggregation so `doc.wallet` với tổng `ledger`; lệch thì báo.

### 12.1 Quy mô theo số người chơi online

Tính theo người chơi online cùng lúc (CCU), không phải số tài khoản. 10.000 tài khoản thường chỉ vài trăm đến khoảng một nghìn CCU lúc cao điểm. Số dưới đây là ước lượng với giả định: ở Sảnh mỗi người khoảng 30 giây một thao tác ghi; mỗi thao tác ghi 3–5 lệnh vào MongoDB; `state` 30–60 KB; một nửa CCU đang trong trận 1v1. Số thật lấy từ bài đo tải ở OA-7.

| CCU | Thao tác ghi/giây | Lệnh ghi DB/giây | Trận cùng lúc | Băng thông nếu luôn trả `state` |
| --- | --- | --- | --- | --- |
| 100 | ~3 | ~15 | ~25 | ~0,2 MB/s |
| 1.000 | ~35 | ~150 | ~250 | ~2 MB/s |
| 10.000 | ~350 | ~1.500 | ~2.500 | ~15–20 MB/s |

**100 CCU.** Một VPS 2 vCPU, 4 GB: Caddy + một tiến trình NestJS + MongoDB replica set một nút (hoặc Atlas bản nhỏ). Không cần đổi thiết kế.

**1.000 CCU.**
- MongoDB tách máy riêng hoặc Atlas, replica set 3 nút.
- API chạy 2 tiến trình để khởi động lại không gián đoạn.
- Bản web Godot đưa lên CDN: tải bản game của người mới là phần tốn băng thông nhất, hơn API.
- Trận chạy ở tiến trình riêng (D8).

**10.000 CCU.** Giữ nguyên nền (API không giữ trạng thái, biên nhận, `revision`, mỗi thao tác một transaction). Đổi bốn chỗ:

| Chỗ nghẽn | Cách sửa |
| --- | --- |
| Băng thông trả `state` | Thao tác ghi chỉ trả `changes`; `state` chỉ ở `GET /me` hoặc khi lệch `revision` |
| Ghi nguyên `doc` mỗi lần | `$set` đúng phần bị đổi theo `changes`; tách `items` thành collection riêng khi kho lớn |
| Sổ giao dịch tăng nhanh | Giữ 90 ngày trong MongoDB, phần cũ ra object storage, số dư chốt theo ngày |
| Nhiều tiến trình API và WebSocket | Redis cho `RateLimiter`, `PushBus` (pub/sub tin chủ động) và bảng ai đang online ở tiến trình nào |

Hạ tầng tham khảo: bộ cân bằng tải, 3–6 tiến trình API, Redis, MongoDB replica set 3 nút trên ổ NVMe (hoặc Atlas hạng trung), nhóm worker trận tự thêm bớt, CDN. Chưa cần sharding MongoDB. Rủi ro lớn nhất ở mức này là CPU của mô phỏng trận, đo ở SD-06: một worker chịu được bao nhiêu trận.

**Đã làm sẵn trong thiết kế để không phải viết lại:** trường `changes` từ đầu; biên nhận giữ 7 ngày; `RateLimiter` và `PushBus` là giao diện; trận tách tiến trình API; bài đo tải ở OA-7.

## 13. Các task và tiêu chí nghiệm thu

Làm theo thứ tự. Mỗi task kết thúc bằng kiểm thử đạt và cập nhật [tiến độ](../STATUS.md), [bộ nhớ](../../MEMORY.md). Task trong repo BE ghi tiến độ ở đây và trong README của repo BE.

### Thứ tự làm

**Trạng thái 2026-12-10:** chưa bắt đầu. Tài liệu đã đủ để làm OA-0 và OA-1.

| Bước | Task | Repo | Cần xong trước | Chốt trước khi làm | Trạng thái |
| --- | --- | --- | --- | --- | --- |
| 1a | OA-0 · Khung BE | BE | — | D4 (REST cùng tên miền) | Chưa làm |
| 1b | OA-1 · Chuẩn bị mã game | game | — | D7 (múi giờ cửa hàng) | Chưa làm |
| 2 | OA-2 · Tài khoản khách, `GET /me` | BE | OA-0; gói khởi đầu và mã lỗi lấy từ OA-1 | D5, D6 | Chưa làm |
| 3 | OA-3 · Client đọc online | game | OA-1, OA-2 | — | Chưa làm |
| 4a | OA-4 nhóm (a) lưu bộ đồ, đổi tên | cả hai | OA-3; ca kiểm thử chung của nhóm từ OA-1 | — | Chưa làm |
| 4b | OA-4 nhóm (b) mua, rèn, gia hạn | cả hai | 4a | — | Chưa làm |
| 4c | OA-4 nhóm (c) hợp thành, dung luyện, cường hóa | cả hai | 4b | — | Chưa làm |
| 4d | OA-4 nhóm (d) hòm, rương | cả hai | 4c | — | Chưa làm |
| 5 | OA-7 phần triển khai: VPS hoặc Atlas, tên miền, sao lưu | BE | 4d | D9 | Chưa làm |
| 6 | OA-6 · Liên kết tài khoản | cả hai | OA-2 (làm sớm hơn được nếu cần thử trên nhiều máy) | Nhà cung cấp đăng nhập | Chưa làm |
| 7 | OA-5 · Khóa bộ đồ, thưởng trận | cả hai | SD-06, 4d | D8 | Chưa làm |
| 8 | OA-7 phần đo tải k6 1.000 CCU | BE | 5, 7 | — | Chưa làm |

**Ghi chú thứ tự:**

- 1a và 1b không phụ thuộc nhau, làm song song hoặc xen kẽ. Nên làm 1b trước nếu chỉ một người: tách `now`/`roll` và xuất ca kiểm thử chung làm lộ ra chỗ khó ở luật kinh tế trước khi viết TS.
- Sau bước 3, game chơi được offline như cũ và xem được kho online, nhưng chưa ghi online. Đây là mốc dừng an toàn đầu tiên.
- OA-4 làm theo nhóm, nhóm nào xong thì mở khóa nút ghi của màn đó. Mỗi nhóm là một mốc dừng an toàn.
- Bước 5 chỉ cần khi muốn cho người khác chơi thử trên mạng; trước đó chạy BE local.
- OA-5 chờ SD-06 (trận online) và D8. Các bước khác không chờ SD-06.
- Khi xong một bước, đổi cột Trạng thái thành **Xong** kèm ngày và commit (game) hoặc PR (BE).

### OA-0 · Khung BE

- Tạo repo `skyline-duel-backend` bằng NestJS 10 (D3), TypeScript strict, lint, Jest.
- `common/` có `AuthGuard` (chưa dùng), `ErrorFilter` trả đúng dạng lỗi mục 7.4, `ValidationPipe` toàn cục. `infra/` có `RateLimiter` và `PushBus` bản RAM sau giao diện.
- `docker-compose.yml` chạy MongoDB replica set một nút; `infra/db` có `withTransaction` và `indexes.ts`; BE dừng khi khởi động nếu MongoDB không phải replica set.
- `GET /api/v1/health` trả phiên bản BE và `catalog_version`.
- `scripts/sync-shared.ts` chép `catalog.json` từ repo game theo commit, tính SHA-256.
- Caddy local phục vụ bản web Godot ở `/` và chuyển `/api` vào BE.
- **Nghiệm thu:** `npm test` đạt; kiểm thử tích hợp chạy một transaction ghi hai collection và hủy được khi lỗi; bản web gọi được `/api/v1/health` cùng tên miền, không lỗi CORS.

### OA-1 · Chuẩn bị mã game (không cần BE)

- Hàm thuần của mọi thao tác ở [2.2](#22-các-thao-tác-ghi-hồ-sơ) nhận `now` và `roll` từ tham số; không còn `randf`, `randi`, `Time.get_unix_time_from_system` bên trong hàm thuần.
- `Shop.day_index` nhận độ lệch múi giờ làm tham số (local: múi giờ máy; online: UTC+7).
- `equipment/operations.gd` và mã lỗi ổn định cho mỗi `*_problem()`.
- Giao diện `Receipts`, bản local quét `ledger` như cũ.
- `equipment/profile_store.gd` với `LocalStore`; UI gọi qua store. Hành vi local không đổi.
- `tools/export_vectors.gd` xuất `tests/vectors/<op>.json`: mỗi ca gồm `doc` vào, `args`, `now`, `roll`, `doc` ra, `result` hoặc `error`. Ít nhất một ca thành công và một ca cho mỗi mã lỗi của mỗi thao tác.
- **Nghiệm thu:** mọi kiểm thử hiện có (`admin_tools`, `loot_box`, `fortune_chest`, `combat_power`, `character_level`, `ui_smoke`…) đạt; `tests/operations.gd` chạy lại toàn bộ `tests/vectors` và khớp.

### OA-2 · Tài khoản khách và đọc hồ sơ

- `auth/` (guest, refresh, logout, middleware), `GET /me`, gói khởi đầu (bản TS của `Profile._starter_profile`, bỏ phần chỉ dành cho local).
- **Nghiệm thu:** kiểm thử tích hợp: tạo khách nhận gói khởi đầu và dòng sổ mở tài khoản đúng một lần; refresh xoay vòng, dùng lại refresh cũ thu hồi cả họ; phiên thứ hai làm phiên đầu nhận `session_replaced`; lệch phiên bản trả `426`; DB chỉ chứa băm của refresh; `doc` của khách mới qua được ca kiểm thử của `Profile._is_supported`.

### OA-3 · Client đọc dữ liệu online

- `net/api_client.gd`, `OnlineStore`, màn chọn Online/Offline, lưu refresh, cảnh báo tài khoản khách.
- Túi, Cửa hàng, Xưởng, Hòm, Rương hiển thị từ `state`; nút ghi tạm khóa với nhãn "Sắp có online".
- Đồng hồ cửa hàng và hạn món theo `server_time`.
- `OnlineStore` xử lý cả `state` lẫn `changes` theo [7.1](#71-quy-ước).
- **Nghiệm thu:** chạy BE local và bản web, tạo khách, đóng mở lại trình duyệt vẫn cùng tài khoản, số dư và kho khớp DB. Tắt BE thì báo mất kết nối, bật lại thì tự nối. `ui_smoke` đạt ở chế độ offline. Render 960×540 và 640×360 không vỡ bố cục. Kiểm thử client: gộp `changes` vào `state` cho ra đúng `state` BE trả ở cùng `revision`; lệch `revision` thì gọi lại `GET /me`.

### OA-4 · Luật kinh tế ở BE và thao tác ghi

Làm từng nhóm, mỗi nhóm một PR trong repo BE và một thay đổi tương ứng ở client: (a) lưu bộ đồ, đổi tên; (b) mua giỏ, đạo cụ trận, bùa, rèn/mua/gia hạn; (c) hợp thành, dung luyện, cường hóa, di chuyển; (d) hòm, rương.

- Chép hàm thuần sang `rules/*.ts`; `rules.vectors.test.ts` chạy toàn bộ `test/vectors` của nhóm và khớp.
- **Nghiệm thu chung cho mỗi đường ghi** (`ops.integration.test.ts`, MongoDB replica set thật):
  - Thành công: `doc`, `revision`, `ledger`, `receipts` đúng.
  - Gửi lại cùng `Idempotency-Key`: cùng kết quả, không trừ hai lần.
  - Cùng khóa khác thân: `request_reused`.
  - Hai yêu cầu song song khi tiền chỉ đủ một: đúng một thành công, một `insufficient_funds`.
  - Lỗi nghiệp vụ: DB không đổi.
  - Ngẫu nhiên: 10.000 lượt cường hóa hoặc mở hòm cho tỉ lệ trong khoảng tin cậy 99% của tỉ lệ công bố.
  - Đối soát ví với sổ khớp sau toàn bộ bộ kiểm thử.
- Chơi thử trên bản web: mỗi màn thao tác được, lỗi hiện đúng câu như bản local.

### OA-5 · Khóa bộ đồ và thưởng trận (sau SD-06)

- Chốt D8, rồi làm theo [mục 11](#11-trận-online-oa-5-sau-sd-06). Thêm `net/push_client.gd`.
- **Nghiệm thu:** đổi đồ sau khi bắt đầu không đổi chỉ số trong trận; nối lại dùng cấu hình đã lưu; thưởng cấp đúng một lần mỗi ghế kể cả khi xử lý kết quả hai lần hoặc BE khởi động lại giữa chừng; client sửa đổi không gọi được thưởng.

### OA-6 · Liên kết tài khoản

- Chốt nhà cung cấp (Google OAuth hoặc email qua dịch vụ xác thực), thêm `POST /auth/link` và `POST /auth/oauth`.
- **Nghiệm thu:** khách liên kết xong, máy thứ hai đăng nhập thấy cùng kho; danh tính đã thuộc tài khoản khác trả lỗi rõ để người chơi chọn; đăng xuất một máy không ảnh hưởng tài khoản.

### OA-7 · Triển khai và vận hành

- VPS hoặc Atlas theo D9, tên miền, Caddy, dịch vụ BE, sao lưu, đối soát, CLI quản trị, log, CDN cho bản web.
- Bài đo tải k6 trong repo BE (`load/`): giả lập 1.000 CCU đăng nhập khách, `GET /me`, mua, cường hóa, mở hòm theo nhịp ở [12.1](#121-quy-mô-theo-số-người-chơi-online); ghi p95, tỉ lệ lỗi, số lần thử lại transaction, CPU và RAM của API và MongoDB vào mục 12.1.
- **Nghiệm thu:** bản web trên tên miền thật dùng được online; khôi phục bản sao lưu vào DB phụ thành công và đối soát khớp; lệnh quản trị ghi đủ `admin_audit` và sổ; khởi động lại BE khi có người chơi không đá phiên và không mất dữ liệu đã xác nhận; bài đo 1.000 CCU có p95 thao tác ghi dưới 200 ms và không lỗi `server_error`.

## 14. Bài học từ DDTank41 và gunny-online

Tra ngày 2026-12-10. Đường dẫn và hàm cụ thể ở [nguồn tham khảo Gunny](../design/gunny-reference-sources.md#tài-khoản-và-lưu-dữ-liệu-người-chơi).

| Chủ đề | DDTank41 (`7fcb552`) | gunny-online (`65a65c7`) | Skyline Duel |
| --- | --- | --- | --- |
| Client và dữ liệu | Client Flash không chạm DB | Client không có khóa Supabase, chỉ backend gọi DB | Giống: Godot là FE |
| Dịch vụ | Nhiều tiến trình: web đăng nhập, Center, Game, Fighting | Một tiến trình Java chạy HTTP và TCP | Một BE; trận thêm sau theo D8 |
| Đăng nhập | Web cấp khóa dùng một lần, client mang sang socket game | Supabase Auth kiểm mật khẩu, backend giữ token trong RAM | JWT + refresh lưu DB, khởi động lại không mất phiên |
| Đăng nhập hai nơi | Đá phiên cũ | Đá phiên cũ, nhớ token bị thay 30 phút | Đá phiên cũ (D6) |
| Kho | Mỗi món một hàng: cấp cường hóa, lỗ khảm, hạn | Mảng bit sở hữu, mảng cấp rèn, không có hạn món | Mỗi món một bản ghi trong `doc.items` |
| Ghi | Sửa RAM, lưu mỗi 10 phút và khi thoát; không transaction | Mỗi thao tác một hàm SQL: khóa, kiểm biên nhận, khóa hàng, ghi | Mỗi thao tác một transaction có biên nhận |
| Chống trùng | Không có (trừ cờ nạp tiền) | 9 bảng biên nhận riêng theo loại | Một collection `receipts` chung |
| Sổ giao dịch | Log mua bán ghi gộp sang DB thống kê | Không có sổ chung | `ledger` chỉ ghi thêm, đối soát hằng ngày |
| Ngẫu nhiên | Máy chủ | Máy chủ | BE, lưu `roll` vào sổ |
| Luật và danh mục | DB → bộ nhớ máy chủ; xuất XML nén cho client | Mã Java chép giống hệt hai phía; giá lặp trong SQL có test đối chiếu | Hai bản luật, khóa bằng ca kiểm thử chung |
| Phiên bản client | — | Lệch `GameRelease` thì trả `UPDATE` | `426 update_required` |
| Trận | Fighting.Server riêng | Trận trong RAM, ghi kết quả sau, mất nếu chết trước khi ghi | Ghi `matches.result` trước khi cấp thưởng |
| Quản trị | Gửi tiền và đồ qua thư, không sửa trực tiếp | Trang admin có mật khẩu môi trường, bảng nhật ký | CLI qua `runOperation`, `admin_audit` |

**Không chép:** lưu định kỳ và ghi đè số dư của DDTank41 (mất tiến độ khi sập, ai ghi sau thắng); bỏ kiểm mật khẩu và cửa hậu cường hóa của DDTank41; TCP không mã hóa và phiên chỉ trong RAM của gunny-online.

## 15. Rủi ro

| Rủi ro | Cách giảm |
| --- | --- |
| Hai bản luật lệch nhau | Ca kiểm thử chung bắt buộc ở OA-1 và OA-4; BE luôn thắng; client hiển thị `state` từ BE |
| Quên chạy MongoDB dạng replica set, transaction không chạy | `docker-compose.yml` dựng sẵn; BE kiểm khi khởi động và dừng nếu không phải replica set |
| `doc` khó truy vấn chéo người chơi | Thống kê đọc từ `ledger`; tách món thành collection riêng khi có giao dịch giữa người chơi |
| Danh mục đổi khi đang có người chơi | `catalog_version` bắt cập nhật; món bị bỏ khỏi danh mục vẫn giữ trong `doc` |
| Tài khoản khách mất khi xóa dữ liệu trình duyệt | Cảnh báo rõ; làm OA-6 trước khi mời người ngoài nhóm |
| CPU mô phỏng trận khi đông người (khoảng 2.500 trận ở 10.000 CCU) | Trận chạy tách tiến trình API (D8); đo số trận mỗi worker ở SD-06 rồi tính số worker |
| Băng thông và ghi DB tăng theo kích thước `state` | Trường `changes` có từ đầu; bật chế độ chỉ gửi `changes` và `$set` từng phần khi đo thấy cần |
| Hai repo lệch commit | `sync-shared` ghi commit nguồn vào `catalog/SOURCE`; `/health` trả commit đó |

## 16. Liên kết

- [SD-06 — PvP bằng mã phòng](sd-06-room-pvp.md) · [Cấu hình trận và nối lại](sd-05-demo-data.md)
- [SD-11 — Lưu trữ dữ liệu người chơi (P2 local)](sd-11-equipment.md#lưu-trữ-dữ-liệu-người-chơi) · [Tiền tệ đề xuất](sd-11-equipment.md#đề-xuất-tiền-tệ-cho-bản-đầu)
- [SD-14 — Bảng quản trị bản debug](sd-14-admin-panel.md) · [SD-16 — Cửa hàng](sd-16-shop.md) · [SD-17 — Hòm](sd-17-loot-box.md) · [SD-18 — Rương](sd-18-fortune-chest.md)
- [MongoDB: transaction](https://www.mongodb.com/docs/manual/core/transactions/) · [MongoDB: replica set để thử nghiệm](https://www.mongodb.com/docs/manual/tutorial/deploy-replica-set-for-testing/) · [Godot HTTPRequest](https://docs.godotengine.org/en/stable/classes/class_httprequest.html) · [Godot Web export và lưu dữ liệu](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)
