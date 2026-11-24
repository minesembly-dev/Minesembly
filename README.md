Vietnamese: # ⛏️ Minesembly

**Khi một thế giới khối được dựng nên từ thanh ghi, bộ nhớ và từng câu lệnh Assembly.**

[![Language](https://img.shields.io/badge/Language-Assembly-6E4C13?style=for-the-badge)](#)
[![Project](https://img.shields.io/badge/Type-Experimental%20Rewrite-8A2BE2?style=for-the-badge)](#)
[![Status](https://img.shields.io/badge/Status-Work%20in%20Progress-FF8C00?style=for-the-badge)](#)
[![License](https://img.shields.io/badge/License-MIT-2EA043?style=for-the-badge)](#)

</div>

---

## 👋 Giới thiệu về Minesembly

**Minesembly** là dự án mình viết lại **Minecraft** bằng ngôn ngữ **Assembly** — không đi qua game engine có sẵn, không dựa vào các thư viện dựng sẵn cồng kềnh, và gần như không có lớp trừu tượng nào đứng giữa mã nguồn với phần cứng.

Ý tưởng bắt đầu từ một câu hỏi khá "điên": *sẽ ra sao nếu một tựa game thế giới khối vốn quen thuộc với những hệ thống lớn lại được tạo nên từ từng ô nhớ, thanh ghi CPU và vòng lặp xử lý thuần túy?* Thay vì nhường phần việc cho framework, **Minesembly** buộc mọi thứ — từ quản lý dữ liệu khối, tính toán vị trí, xử lý thao tác người chơi cho tới cách chương trình vận hành — phải được sắp xếp rõ ràng ở tầng thấp.

Dự án này vừa là một thử thách kỹ thuật, vừa là sân chơi để mình rèn tư duy hệ thống và hiểu sâu hơn cách máy tính thực sự chạy một chương trình game từ bên trong.

### Vì sao làm dự án này?

- **Chạm sát phần cứng:** Hiểu rõ bộ nhớ, stack, thanh ghi và chi phí của từng phép toán thay vì chỉ gọi hàm có sẵn.
- **Tái khám phá Minecraft theo cách khác:** Nhìn lại cơ chế cốt lõi của một trò chơi hộp cát dưới góc nhìn lập trình hệ thống.
- **Học qua thực hành:** Vừa viết code, vừa debug từng lỗi nhỏ để thấy cách một hệ thống phức tạp hình thành từ những khối xây dựng đơn giản nhất.

### Dự án này dành cho ai?

- Người tò mò về **Assembly**, lập trình tầng thấp và cách phần mềm giao tiếp với phần cứng.
- Người thích các dự án **viết lại từ đầu (`from scratch`)**, thử nghiệm lạ và mang tính khám phá.
- Bất kỳ ai muốn theo dõi quá trình một ý tưởng "khó nhằn" từng bước thành hình trên GitHub.

> 📌 **Ghi chú:** **Minesembly** đang trong quá trình phát triển dần từng phần. Nhiều tính năng còn sơ khai hoặc đang được tinh chỉnh, nên cấu trúc mã nguồn và cách vận hành có thể thay đổi theo từng bản cập nhật.


English: # ⛏️ Minesembly

**Building a blocky world from registers, raw memory, and pure Assembly instructions.**

[![Language](https://img.shields.io/badge/Language-Assembly-6E4C13?style=for-the-badge)](#)
[![Project](https://img.shields.io/badge/Type-Experimental%20Rewrite-8A2BE2?style=for-the-badge)](#)
[![Status](https://img.shields.io/badge/Status-Work%20in%20Progress-FF8C00?style=for-the-badge)](#)
[![License](https://img.shields.io/badge/License-MIT-2EA043?style=for-the-badge)](#)

[Tiếng Việt](./README.vi.md) • **English**

</div>

---

## 👋 About Minesembly

**Minesembly** is my attempt at rewriting **Minecraft** in **Assembly** — no pre-built game engine, no heavy runtime abstractions, and almost nothing sitting between the code and the hardware.

The project started with a slightly crazy question: *what would it take to recreate a familiar block-building sandbox game out of raw memory layouts, CPU registers, and low-level loops?* Instead of letting a framework handle the heavy lifting, **Minesembly** forces every piece — from storing block data and calculating positions to handling player input — to be explicitly structured close to the metal.

It is both a technical challenge and a playground for sharpening systems thinking and understanding how a game actually runs under the hood.

### Why build this?

- **Close to the hardware:** See firsthand how memory, the stack, registers, and instruction costs work without high-level shortcuts.
- **Reimagining Minecraft from scratch:** Strip a sandbox game down to its core mechanics and rebuild it at the systems level.
- **Learning by doing:** Write, break, and debug low-level code step by step to watch complex behavior emerge from simple building blocks.

### Who is this for?

- Anyone curious about **Assembly**, low-level programming, and how software talks directly to hardware.
- Developers who enjoy **from-scratch experiments** and unconventional coding challenges.
- Anyone who wants to follow along as an ambitious idea slowly takes shape on GitHub.

> 📌 **Note:** **Minesembly** is actively evolving piece by piece. Many features are still early-stage or experimental, so the codebase structure and behavior may change across updates.
