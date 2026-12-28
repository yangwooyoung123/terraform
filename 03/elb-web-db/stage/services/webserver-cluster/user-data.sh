#!/bin/bash
dnf install -y httpd
cat > /var/www/html/index.html <<'EOF'
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>yangwooyoung server</title>
<style>
  /* ===== 37-COLOR PALETTE (이 외의 색은 쓰지 않음) ===== */
  :root {
    /* 무채/남색 계열 */
    --c01:#0b0b14; --c02:#141428; --c03:#1e1e3f; --c04:#2a2a5a; --c05:#3b3b7a;
    --c06:#50509c; --c07:#6b6bc0; --c08:#9090e0; --c09:#c0c0f8; --c10:#f4f4ff;
    /* 레드/웜 계열 */
    --c11:#2b0f2e; --c12:#5a1846; --c13:#8c1c5a; --c14:#c2245e; --c15:#ff3366;
    --c16:#ff6b6b; --c17:#ff9466; --c18:#ffb347; --c19:#ffd23f; --c20:#fff275;
    /* 그린/쿨 계열 */
    --c21:#c9f26b; --c22:#7bd94a; --c23:#2fbf5a; --c24:#18946a; --c25:#106b6b;
    --c26:#0f4c75; --c27:#1b7fc4; --c28:#2fb3ff; --c29:#6fe3ff; --c30:#b8f6ff;
    /* 퍼플/핑크 계열 */
    --c31:#7a3cff; --c32:#a66bff; --c33:#d49bff; --c34:#ff8ce0;
    /* 브라운 계열 */
    --c35:#5c3a21; --c36:#8a5a2b; --c37:#c48a4a;

    --px: min(1.2vw, 12px);
  }

  * { margin:0; padding:0; box-sizing:border-box; }

  html, body { height:100%; }

  body {
    background: var(--c01);
    color: var(--c10);
    font-family: "Courier New", ui-monospace, monospace;
    font-weight: bold;
    image-rendering: pixelated;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 40px;
    overflow: hidden;
    background-image:
      linear-gradient(var(--c02) 2px, transparent 2px),
      linear-gradient(90deg, var(--c02) 2px, transparent 2px);
    background-size: 32px 32px;
  }

  /* 픽셀 별 */
  .stars, .stars::after {
    position: fixed; top: 0; left: 0;
    width: 4px; height: 4px;
    box-shadow:
      8vw 12vh var(--c09), 22vw 6vh var(--c29), 37vw 18vh var(--c20),
      55vw 9vh var(--c10), 71vw 15vh var(--c34), 88vw 7vh var(--c09),
      12vw 82vh var(--c28), 30vw 90vh var(--c19), 48vw 85vh var(--c33),
      66vw 92vh var(--c10), 81vw 80vh var(--c21), 94vw 88vh var(--c29),
      4vw 45vh var(--c08), 96vw 50vh var(--c32);
    animation: blink 2s steps(2) infinite;
  }
  .stars::after {
    content: "";
    box-shadow:
      16vw 28vh var(--c10), 43vw 4vh var(--c30), 62vw 25vh var(--c18),
      77vw 32vh var(--c09), 26vw 70vh var(--c22), 58vw 74vh var(--c16),
      90vw 66vh var(--c30), 6vw 64vh var(--c33);
    animation-delay: 1s;
  }

  /* 메인 이름 */
  .frame {
    position: relative;
    padding: calc(var(--px) * 3) calc(var(--px) * 3.5);
    background: var(--c02);
    box-shadow:
      0 calc(var(--px) * -1) 0 var(--c31),
      0 var(--px) 0 var(--c31),
      calc(var(--px) * -1) 0 0 var(--c31),
      var(--px) 0 0 var(--c31),
      calc(var(--px) * 2) calc(var(--px) * 2) 0 var(--c12);
  }

  #server {
    --px: calc(min(1.2vw, 12px) * 0.75);
    margin-top: calc(min(1.2vw, 12px) * 2.5);
    justify-content: center;
  }

  #name, #server {
    display: grid;
    grid-auto-flow: column;
    gap: 0;
    filter: drop-shadow(calc(var(--px) * 0.6) calc(var(--px) * 0.6) 0 var(--c11));
  }

  .letter {
    display: grid;
    grid-template-columns: repeat(5, var(--px));
    grid-template-rows: repeat(7, var(--px));
    margin-right: var(--px);
    animation: hop 1.6s steps(4) infinite;
  }
  .letter:last-child { margin-right: 0; }

  .p { width: var(--px); height: var(--px); }

  /* 문자별 무지개 색 (12글자) */
  .l0  .on { background: var(--c15); }
  .l1  .on { background: var(--c16); }
  .l2  .on { background: var(--c17); }
  .l3  .on { background: var(--c18); }
  .l4  .on { background: var(--c19); }
  .l5  .on { background: var(--c21); }
  .l6  .on { background: var(--c22); }
  .l7  .on { background: var(--c29); }
  .l8  .on { background: var(--c28); }
  .l9  .on { background: var(--c32); }
  .l10 .on { background: var(--c33); }
  .l11 .on { background: var(--c34); }

  /* 각 픽셀 하이라이트/그림자 */
  .on { box-shadow: inset calc(var(--px) * -0.25) calc(var(--px) * -0.25) 0 var(--c13); }
  .hi { box-shadow: inset calc(var(--px) * 0.25) calc(var(--px) * 0.25) 0 var(--c10); }

  /* 서브 텍스트 */
  .sub {
    font-size: 16px;
    letter-spacing: 6px;
    color: var(--c30);
  }
  .sub b { color: var(--c22); }
  .cursor {
    display: inline-block;
    width: 12px; height: 18px;
    background: var(--c20);
    vertical-align: middle;
    animation: blink 1s steps(2) infinite;
  }
  /* DB 정보 */
  .db {
    max-width: 90vw;
    font-size: 14px;
    line-height: 1.8;
    text-align: center;
    overflow-wrap: anywhere;
    color: var(--c19);
  }

  @media (max-width: 700px) {
    .sub { font-size: 12px; letter-spacing: 3px; }
  }

  @keyframes blink { 50% { opacity: 0; } }
  @keyframes hop {
    0%, 100% { transform: translateY(0); }
    25% { transform: translateY(calc(var(--px) * -1)); }
    50% { transform: translateY(0); }
  }
</style>
</head>
<body>
  <div class="stars"></div>

  <div class="frame">
    <div id="name" aria-label="yangwooyoung"></div>
    <div id="server" aria-label="server"></div>
  </div>

  <p class="sub"><b>&gt;</b> HELLO, WORLD <span class="cursor"></span></p>

  <div class="db">
    <p>DB address: ${db_address}</p>
    <p>DB port: ${db_port}</p>
  </div>

<script>
  // 5x7 픽셀 폰트
  const FONT = {
    Y:["10001","10001","01010","00100","00100","00100","00100"],
    A:["01110","10001","10001","11111","10001","10001","10001"],
    N:["10001","11001","10101","10011","10001","10001","10001"],
    G:["01110","10001","10000","10111","10001","10001","01111"],
    W:["10001","10001","10001","10101","10101","11011","10001"],
    O:["01110","10001","10001","10001","10001","10001","01110"],
    U:["10001","10001","10001","10001","10001","10001","01110"],
    S:["01111","10000","10000","01110","00001","00001","11110"],
    E:["11111","10000","10000","11110","10000","10000","11111"],
    R:["11110","10001","10001","11110","10100","10010","10001"],
    V:["10001","10001","10001","10001","10001","01010","00100"],
    "1":["00100","01100","00100","00100","00100","00100","01110"],
    "2":["01110","10001","00001","00010","00100","01000","11111"],
    " ":["00000","00000","00000","00000","00000","00000","00000"]
  };

  render("YANGWOOYOUNG", document.getElementById("name"));
  render("SERVER", document.getElementById("server"));

  function render(text, box) {
  [...text].forEach((ch, i) => {
    const letter = document.createElement("div");
    letter.className = "letter l" + i;
    letter.style.animationDelay = (i * 0.1) + "s";
    FONT[ch].forEach((row, r) => {
      [...row].forEach((bit, c) => {
        const p = document.createElement("div");
        p.className = "p";
        if (bit === "1") {
          p.classList.add("on");
          // 왼쪽 위 픽셀에 하이라이트
          const up = r === 0 || FONT[ch][r - 1][c] === "0";
          const left = c === 0 || row[c - 1] === "0";
          if (up && left) p.classList.add("hi");
        }
        letter.appendChild(p);
      });
    });
    box.appendChild(letter);
  });
  }
</script>
</body>
</html>
EOF
systemctl enable --now httpd
