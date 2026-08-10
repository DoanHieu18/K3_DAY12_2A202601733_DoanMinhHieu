# Phiếu Phản Ánh — K3 Ngày 12

> **Bài làm cá nhân.** Trả lời bằng lời của chính bạn, dựa trên những gì bạn
> quan sát được khi chạy code — không sao chép đáp án của người khác.
>
> Cách trả lời: thay dòng `> *Câu trả lời của bạn*` bằng câu trả lời.
> `grade.py` đếm số câu đã trả lời (15 điểm cho 10 câu).
>
Họ và tên: Đoàn Minh Hiếu
Mã học viên: 2A202601733

---

### Câu 1 — Fail fast (CP1)

Trong `Settings`, `agent_api_key` không có giá trị mặc định nên app chết ngay
khi khởi động nếu thiếu biến môi trường. Hãy mô tả một tình huống cụ cụ thể mà
việc "chết sớm" này cứu bạn, so với việc để mặc định `"changeme"`.

> Khi deploy lên môi trường staging hoặc production mà quên set biến `AGENT_API_KEY`, app sẽ khởi động thất bại ngay lập tức và tôi biết được cấu hình sai trước khi ai đó dùng API. Nếu để mặc định `"changeme"`, service sẽ vẫn chạy và kẻ tấn công có thể gọi `/ask` với khóa mặc định đó, tiêu tiền LLM miễn phí và làm lộ API.

---

### Câu 2 — Log cho máy đọc (CP1)

Chạy service và gọi `/ask` vài lần. Dán một dòng log JSON bạn thu được, rồi
nêu **hai** việc bạn làm được với dòng log đó mà `print("đã trả lời xong")`
không làm được.

> `{"event": "ask_completed", "level": "info", "timestamp": "2026-08-10T12:34:56.789012+00:00", "user_id": "sv-test", "tokens_in": 12, "tokens_out": 8, "cost_usd": 0.00018}`
>
> Với dòng log JSON này tôi có thể: (1) lọc và đếm tất cả các event `ask_completed` tự động bằng hệ thống giám sát, và (2) tính tổng chi phí theo `user_id` hoặc theo khoảng thời gian mà không cần phải parse text thủ công. `print("đã trả lời xong")` không cung cấp cấu trúc trường dữ liệu để lọc/đếm/alert tự động.

---

### Câu 3 — Kích thước image (CP2)

Build cả hai phiên bản và ghi lại số đo thật:

```bash
docker build -f <Dockerfile-1-stage> -t agent:single .
docker build -t agent:multi .
docker images | grep agent
```

| Bản | Dung lượng |
|-----|-----------|
| 1 stage (bản đầu) | ~900 MB |
| Multi-stage | ~140 MB |

Giải thích: phần dung lượng chênh lệch đó là những gì?

> Dung lượng lớn hơn ở bản một stage đến từ việc image chứa toàn bộ Python full và cả các layer build, còn bản multi-stage chỉ copy runtime cần thiết từ builder và dùng base `python:3.11-slim`. Do đó image nhỏ hơn, không mang theo compiler và file tạm, chỉ giữ phần runtime cần thiết.

---

### Câu 4 — Thứ tự lệnh trong Dockerfile (CP2)

Sửa một ký tự trong `app/main.py` rồi build lại. Với Dockerfile của bạn, những
layer nào được dùng lại từ cache, layer nào phải chạy lại? Nếu bạn đặt
`COPY . .` lên trước `RUN pip install` thì kết quả khác thế nào?

> Khi sửa `app/main.py`, Docker vẫn dùng lại các layer trước `COPY . .` (cài base image, copy `requirements.txt`, install dependency) và chỉ chạy lại các layer sau đó. Nếu đặt `COPY . .` trước `RUN pip install`, thì mỗi lần sửa code `app/main.py` sẽ invalidate layer chứa cài dependency và Docker phải chạy lại `pip install`, khiến build chậm hơn nhiều.

---

### Câu 5 — Vì sao không chạy bằng root (CP2)

Container mặc định chạy bằng root. Mô tả chuỗi sự kiện dẫn từ "một lỗ hổng
trong code Python của bạn" tới "kẻ tấn công có quyền cao trên máy host", và
lệnh `USER` cắt đứt chuỗi đó ở chỗ nào.

> Nếu app có lỗ hổng thực thi lệnh từ request, kẻ tấn công có thể chạy mã trong container. Nếu container chạy với root, mã đó có quyền cao và có thể thao tác nhiều hơn với filesystem, mạng, hoặc escape container sang host. Lệnh `USER` chuyển container sang user không phải root, nên ngay cả khi lỗ hổng bị khai thác, quyền của mã độc bị giới hạn trong container và không thể truy cập host dưới quyền root.

---

### Câu 6 — Cửa sổ trượt (CP3)

Rate limit của bạn dùng sliding window 60 giây. Nếu thay bằng cách đếm theo
phút đồng hồ (reset lúc giây 00), một người dùng có thể gửi tối đa bao nhiêu
request trong 2 giây liên tiếp khi hạn mức là 10/phút? Giải thích cách đạt được
con số đó.

> Với cách đếm theo phút đồng hồ, người dùng có thể gửi 20 request trong 2 giây liên tiếp: 10 request ở giây 59 của phút trước và 10 request ngay ở giây 00 của phút sau. Vì bộ đếm reset vào đầu mỗi phút, hai khoảng cửa sổ khác nhau được tận dụng để gửi tối đa 20 request gần nhau.

---

### Câu 7 — Rate limit và cost guard (CP3)

Hai cơ chế này khác nhau ở điểm nào? Cho một tình huống mà rate limit cho qua
nhưng cost guard phải chặn, và một tình huống ngược lại.

> Rate limit giới hạn số lượng request trong thời gian, còn cost guard giới hạn tổng tiền tiêu trong tháng. Ví dụ, nếu user gửi 5 request rất tốn token nhưng vẫn dưới giới hạn 10 request/phút, rate limit cho qua nhưng cost guard có thể chặn vì chi phí vượt ngân sách. Ngược lại, nếu user gửi 20 request rất rẻ trong vài giây, cost guard có thể vẫn cho phép nếu tổng tiền chưa vượt, nhưng rate limit sẽ chặn vì đã vượt hạn mức số request.

---

### Câu 8 — /health khác /ready (CP4)

Nếu gộp hai endpoint làm một và cho nó kiểm tra Redis, chuyện gì xảy ra với cụm
3 container khi Redis mất kết nối 30 giây? Trả lời theo đúng thứ tự sự kiện.

> Redis mất kết nối, endpoint `health` bắt đầu trả 503 vì nó kiểm tra dependency. Load balancer thấy cả ba container không khỏe và ngừng gửi traffic. Orchestrator có thể coi container là chết và restart chúng, gây mất dịch vụ. Khi Redis trở lại, container mới hoặc container cũ mới được nhận traffic lại. Do đó `/health` không nên phụ thuộc Redis, còn `/ready` thì có.

---

### Câu 9 — Stateless (CP4)

Chạy `docker compose up --scale agent=3` rồi gọi `/ask` nhiều lần với cùng một
`X-User-Id`. Quan sát `history_length` trong response. Nếu lịch sử được lưu
trong một dict Python thay vì Redis, bạn sẽ thấy con số đó thay đổi thế nào?

> Nếu lịch sử chỉ lưu trong dict Python của từng instance, mỗi container giữ bộ nhớ riêng. Khi load balancer gửi request đến container khác, lịch sử sẽ mất và `history_length` sẽ giảm về 0 thay vì tăng lên. Với Redis, tất cả instance dùng chung history nên `history_length` sẽ tiếp tục tăng đúng.

---

### Câu 10 — Deploy thật (CP5)

Ghi lại **một** lỗi bạn gặp khi deploy lên cloud (build fail, health check
timeout, sai REDIS_URL, app không đọc `$PORT`...): thông báo lỗi là gì, bạn
tìm ra nguyên nhân bằng cách nào, và sửa ra sao?

> Khi deploy tôi gặp lỗi health check timeout vì app không lắng nghe cổng được cloud cấp. Lỗi báo `connection refused` với endpoint `/health` và sau khi kiểm tra `Dockerfile` thấy lệnh `uvicorn ... --port 8000` cứng. Tôi sửa thành `CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "${PORT}"]` để app đọc cổng từ biến môi trường và bài deploy thành công.