# Day 0 Baseline — Subscription Billing App

Codebase này được viết **cố ý** theo phong cách junior để làm baseline refactor trong roadmap 6 tháng Junior → Middle Engineer. **Không sửa** bất kỳ smell nào trước tuần tương ứng trong lịch.

---

## Cách chạy (Docker)

```bash
# Khởi động containers
docker-compose up -d

# Bundle install (chạy bên trong container)
docker-compose exec web bundle install

# Tạo database và chạy migrations
docker-compose exec web rails db:create
docker-compose exec web rails db:migrate

# Nạp seed data
docker-compose exec web rails db:seed

# Kiểm tra app
curl http://localhost:3000/up
```

---

## 10 Code Smells & Lịch Refactor

### Smell 1 — God Model
**Vị trí:** `app/models/user.rb`

`User` xử lý authentication (`authenticateUser`, `has_secure_password`), gửi mail (`sendWelcomeEmail`), tính billing (`calc_billing`), ghi activity log (`log_activ`), và xử lý thanh toán (`process_it`) — tất cả trong một class. Vi phạm Single Responsibility Principle.

**Tuần fix: Tuần 11–12**
> Bài học: Single Responsibility Principle, tách concerns ra module/service (Concerns, Service Objects, ActiveSupport::Concern).

---

### Smell 2 — Naming mơ hồ
**Vị trí:** `app/models/user.rb`, `app/models/subscription.rb`, `app/models/order.rb`

Biến: `data`, `tmp`, `tmp2`, `calc`, `u`, `s`, `o`, `gw`.
Method: `process_it`, `handle`, `doStuff`, `calc_billing`, `log_activ`, `data`, `calc`.

**Tuần fix: Tuần 1–2**
> Bài học: Meaningful names — biến và method tên phải nói rõ ý định, đọc xong biết làm gì ngay.

---

### Smell 3 — Comment kiểu "What" thừa
**Vị trí:** Toàn bộ codebase (đặc biệt `user.rb`, `subscriptions_controller.rb`)

Mọi comment đều nhắc lại điều code đã nói: `# find user by email` ngay trên `find_by(email: em)`, `# multiply by 100 to convert to cents` ngay trên `* 100`. Không có comment "why" nào giải thích quyết định thiết kế.

**Tuần fix: Tuần 3–4**
> Bài học: Code tự giải thích bằng tên tốt; comment chỉ giải thích *tại sao*, không giải thích *cái gì*.

---

### Smell 4 — Long Method / Abstraction lẫn lộn
**Vị trí:** `app/controllers/subscriptions_controller.rb#create` (~70 dòng)

Method `create` làm tất cả: validate input, tính giá, tính thuế, khởi tạo gateway, charge card, tạo subscription, tạo order, tạo invoice, gửi mail, ghi log — tất cả trong một flow tuần tự phẳng.

**Tuần fix: Tuần 7–8**
> Bài học: Extract Method, Single Level of Abstraction, mỗi method chỉ làm 1 việc.

---

### Smell 5 — Fat Controller
**Vị trí:** `app/controllers/subscriptions_controller.rb`

Controller gọi trực tiếp: `PaymentGateway.new`, `File.open("log/...")`, `UserMailer.payment_success`, xây dựng nhiều ActiveRecord objects. Không có Service Object nào được dùng.

**Tuần fix: Tuần 9–10**
> Bài học: Service Objects pattern — controller chỉ nhận request, gọi service, render response.

---

### Smell 6 — Hardcode Dependency (no injection)
**Vị trí:** `app/models/user.rb#process_it`, `app/controllers/subscriptions_controller.rb#create`

```ruby
gw = PaymentGateway.new   # hardcoded, không inject được
result = gw.charge(...)
```

Không thể stub/mock `PaymentGateway` trong test mà không monkey-patch. Khó switch sang gateway khác.

**Tuần fix: Tuần 13–14**
> Bài học: Dependency Injection — nhận dependency qua constructor thay vì khởi tạo bên trong; dễ test, dễ swap.

---

### Smell 7 — If/elsif dài (thiếu Polymorphism)
**Vị trí:** `app/models/subscription.rb#getStatusLabel`

```ruby
if ... status == "trial"
elsif ... status == "active" && ...
elsif ... status == "active" && ...
elsif status == "past_due"
elsif status == "canceled"
elsif status == "suspended"
else ...
end
```

6 nhánh, logic tính toán rải rác. Thêm trạng thái mới = phải sửa method này.

**Tuần fix: Tuần 15–17**
> Bài học: Replace Conditional with Polymorphism / State Pattern — mỗi trạng thái là một object biết cách mô tả mình.

---

### Smell 8 — Không có test nào
**Vị trí:** Toàn bộ project (không có `spec/` hay `test/` files)

Zero test coverage. Không có unit test, integration test, hay request spec. Refactor bất kỳ smell nào ở trên đều không có lưới an toàn.

**Tuần fix: Tuần 19–22**
> Bài học: TDD/BDD với RSpec — viết test trước khi refactor (characterization tests), sau đó refactor tự tin.

---

### Smell 9 — Style không nhất quán
**Vị trí:** Toàn bộ codebase

Mix camelCase và snake_case trong cùng một project:
- `authenticateUser`, `sendWelcomeEmail`, `getStatusLabel`, `doStuff` — camelCase (không phải Ruby convention)
- `calc_billing`, `log_activ`, `process_it` — snake_case (đúng)
- `amountInCents`, `transactionId` trong `PaymentGateway` — camelCase

**Tuần fix: Tuần 5–6**
> Bài học: Ruby style guide + RuboCop — setup `.rubocop.yml`, enforce convention tự động, PR không pass nếu style sai.

---

### Smell 10 — Magic Numbers / Magic Strings
**Vị trí:** `user.rb`, `subscription.rb`, `subscriptions_controller.rb`

```ruby
tmp2 = 9.99         # basic plan price — không có tên
tmp2 = 29.99        # pro plan price
tmp2 = 99.99        # enterprise plan price
calc = tmp2 * 1.1   # tax rate 10% — con số ma thuật
s.amount * 100      # cents conversion — magic 100
Date.today + 30     # trial period — magic 30
```

**Tuần fix: Tuần 3–4**
> Bài học: Replace Magic Number with Named Constant — `TAX_RATE = 0.1`, `TRIAL_PERIOD_DAYS = 30`, v.v.

---

## Tóm tắt lịch 6 tháng

| Tuần   | Smell # | Chủ đề                        |
|--------|---------|-------------------------------|
| 1–2    | #2      | Naming (biến & method)        |
| 3–4    | #10     | Magic Numbers → Constants     |
| 5–6    | #9      | Style → RuboCop setup         |
| 7–8    | #4      | Long Method → Extract Method  |
| 9–10   | #5      | Fat Controller → Service Object |
| 11–12  | #3      | Comments: what vs why         |
| 13–14  | #1      | God Model → SRP / Concerns    |
| 15–16  | #6      | Dependency Injection          |
| 17–18  | #7      | If/elsif → Polymorphism       |
| 19–22  | #8      | Viết Test (RSpec) cho code đã refactor |
| 23–24  | All     | Final review: before vs after |

---

*Day 0 committed: 2026-06-17. Mục tiêu: middle-level Ruby/Rails engineer sau 24 tuần.*
