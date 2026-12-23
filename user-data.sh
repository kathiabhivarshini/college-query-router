#!/bin/bash
dnf install -y nginx
systemctl enable --now nginx
cat > /usr/share/nginx/html/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Admission Assistant | Your College Name</title>
<style>
  *{box-sizing:border-box;margin:0;padding:0}
  body{font-family:"Segoe UI",Arial,sans-serif;background:#eef2f7;color:#1f2937;min-height:100vh;display:flex;flex-direction:column}
  header{background:linear-gradient(135deg,#1e3a8a,#2563eb);color:#fff;padding:28px 20px;text-align:center}
  header h1{font-size:26px;margin-bottom:6px}
  header p{opacity:.9;font-size:15px}
  main{flex:1;width:100%;max-width:760px;margin:-20px auto 20px;padding:0 16px}
  .card{background:#fff;border-radius:14px;box-shadow:0 6px 24px rgba(0,0,0,.1);overflow:hidden}
  .chips{padding:16px;border-bottom:1px solid #e5e7eb}
  .chips span{display:block;font-size:13px;color:#6b7280;margin-bottom:8px}
  .chip{display:inline-block;background:#eff6ff;color:#1d4ed8;border:1px solid #bfdbfe;border-radius:20px;padding:7px 14px;margin:0 6px 8px 0;font-size:13px;cursor:pointer}
  .chip:hover{background:#dbeafe}
  #chat{height:340px;overflow-y:auto;padding:18px;display:flex;flex-direction:column;gap:12px;background:#f9fafb}
  .msg{max-width:80%;padding:11px 15px;border-radius:14px;font-size:15px;line-height:1.45}
  .bot{background:#fff;border:1px solid #e5e7eb;align-self:flex-start;border-bottom-left-radius:4px}
  .user{background:#2563eb;color:#fff;align-self:flex-end;border-bottom-right-radius:4px}
  .warn{background:#fff7ed;border-color:#fed7aa;color:#9a3412}
  .tag{display:block;font-size:11px;color:#6b7280;margin-top:6px;text-transform:uppercase;letter-spacing:.5px}
  .typing span{display:inline-block;width:7px;height:7px;margin:0 2px;background:#9ca3af;border-radius:50%;animation:b 1s infinite}
  .typing span:nth-child(2){animation-delay:.15s}.typing span:nth-child(3){animation-delay:.3s}
  @keyframes b{0%,60%,100%{transform:translateY(0)}30%{transform:translateY(-6px)}}
  .bar{display:flex;gap:10px;padding:14px;border-top:1px solid #e5e7eb;background:#fff}
  .bar input{flex:1;padding:12px 14px;border:1px solid #d1d5db;border-radius:10px;font-size:15px;outline:none}
  .bar input:focus{border-color:#2563eb;box-shadow:0 0 0 3px #dbeafe}
  .bar button{background:#2563eb;color:#fff;border:0;border-radius:10px;padding:0 24px;font-size:15px;font-weight:600;cursor:pointer}
  .bar button:hover{background:#1d4ed8}
  .bar button:disabled{background:#93c5fd;cursor:not-allowed}
  footer{text-align:center;font-size:12px;color:#6b7280;padding:14px}
  @media(max-width:480px){header h1{font-size:21px}.msg{max-width:92%}}
</style>
</head>
<body>
<header>
  <h1>🎓 Your College Name</h1>
  <p>Admission Query Assistant: instant answers, any time</p>
</header>
<main>
  <div class="card">
    <div class="chips">
      <span>Popular questions</span>
      <div id="chips"></div>
    </div>
    <div id="chat">
      <div class="msg bot">Hello! 👋 Ask me about deadlines, documents, fees, eligibility, hostel or scholarships.</div>
    </div>
    <div class="bar">
      <input id="q" maxlength="500" placeholder="Type your question here..." autocomplete="off">
      <button id="btn">Ask</button>
    </div>
  </div>
</main>
<footer>Powered by AWS Lambda · DynamoDB · CloudWatch · Hosted on EC2<br>Demo data for project purposes | Your College Name</footer>
<script>
  const URL_API = "YOUR_FUNCTION_URL";
  const chat = document.getElementById("chat"), q = document.getElementById("q"), btn = document.getElementById("btn");
  const samples = ["What is the last date to apply?","Which documents are required?","What is the fee structure?",
                   "Are scholarships available?","Is hostel available?","How do I track my application?"];

  samples.forEach(function(s){
    const c = document.createElement("div");
    c.className = "chip"; c.textContent = s;
    c.onclick = function(){ q.value = s; ask(); };
    document.getElementById("chips").appendChild(c);
  });

  function add(text, cls, tag){
    const d = document.createElement("div");
    d.className = "msg " + cls;
    d.textContent = text;
    if (tag){ const t = document.createElement("span"); t.className = "tag"; t.textContent = tag; d.appendChild(t); }
    chat.appendChild(d); chat.scrollTop = chat.scrollHeight;
    return d;
  }

  async function ask(){
    const text = q.value.trim();
    if (!text) return;
    add(text, "user"); q.value = ""; btn.disabled = true;
    const wait = add("", "bot typing");
    wait.innerHTML = "<span></span><span></span><span></span>";
    try {
      const r = await fetch(URL_API, {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({query: text})
      });
      const d = await r.json();
      wait.remove();
      if (d.answer) add(d.answer, d.matched ? "bot" : "bot warn", d.matched ? "Topic: " + d.category.replace(/_/g," ") : "Not in database, logged for staff");
      else add(d.error || "Something went wrong.", "bot warn");
    } catch (e) {
      wait.remove(); add("Could not reach the server. Please try again.", "bot warn");
    }
    btn.disabled = false; q.focus();
  }

  btn.onclick = ask;
  q.addEventListener("keydown", function(e){ if (e.key === "Enter") ask(); });
</script>
</body>
</html>
EOF
