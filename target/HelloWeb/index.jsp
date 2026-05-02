<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Smart Health Prediction App</title>
  <style>
    body {
      font-family: Arial, sans-serif;
      background: linear-gradient(to right, #e0f7fa, #ffffff);
      margin: 0;
      padding: 0;
    }
    .container {
      max-width: 900px;
      margin: auto;
      padding: 20px;
    }
    .hidden { display: none; }
    nav button {
      margin-right: 10px;
    }
    .card {
      background: white;
      padding: 20px;
      margin: 10px 0;
      border-radius: 8px;
      box-shadow: 0 0 10px rgba(0,0,0,0.1);
    }
  </style>
</head>
<body>
  <div class="container">
    <h1>Smart Health Prediction App</h1>
    <div id="loginView">
      <h2>Login</h2>
      <input id="loginUsername" placeholder="Username" />
      <input id="loginPassword" type="password" placeholder="Password" />
      <select id="loginRole">
        <option value="user">User</option>
        <option value="doctor">Doctor</option>
        <option value="admin">Admin</option>
      </select>
      <button onclick="login()">Login</button>
      <p>Don't have an account? <a href="#" onclick="switchView('registerView')">Register</a></p>
    </div>

    <div id="registerView" class="hidden">
      <h2>Register</h2>
      <input id="regUsername" placeholder="Username" />
      <input id="regPassword" type="password" placeholder="Password" />
      <select id="regRole">
        <option value="user">User</option>
        <option value="doctor">Doctor</option>
      </select>
      <button onclick="register()">Register</button>
      <p>Already have an account? <a href="#" onclick="switchView('loginView')">Login</a></p>
    </div>

    <div id="userView" class="hidden">
      <h2>Welcome, <span id="userWelcome"></span></h2>
      <nav>
        <button onclick="switchUserSection('predict')">Predict Disease</button>
        <button onclick="switchUserSection('reminders')">Reminders</button>
        <button onclick="switchUserSection('feedback')">Feedback</button>
        <button onclick="logout()">Logout</button>
      </nav>
      <div id="predict" class="card hidden">
        <h3>Disease Prediction</h3>
        <textarea id="symptoms" placeholder="Enter symptoms..."></textarea>
        <button onclick="predictDisease()">Predict</button>
        <p id="predictionResult"></p>
      </div>
      <div id="reminders" class="card hidden">
        <h3>Reminders</h3>
        <input id="reminderText" placeholder="Reminder text" />
        <input type="datetime-local" id="reminderTime" />
        <button onclick="addReminder()">Add</button>
        <ul id="reminderList"></ul>
      </div>
      <div id="feedback" class="card hidden">
        <h3>Feedback</h3>
        <textarea id="feedbackText" placeholder="Enter feedback..."></textarea>
        <button onclick="submitFeedback()">Submit</button>
      </div>
    </div>

    <div id="doctorView" class="hidden">
      <h2>Welcome Doctor, <span id="docWelcome"></span></h2>
      <nav>
        <button onclick="switchDoctorSection('patients')">View Patient History</button>
        <button onclick="logout()">Logout</button>
      </nav>
      <div id="patients" class="card hidden">
        <h3>Patient Histories</h3>
        <ul id="patientHistoryList"></ul>
      </div>
    </div>

    <div id="adminView" class="hidden">
      <h2>Welcome Admin</h2>
      <nav>
        <button onclick="loadAdminData('users')">View Users</button>
        <button onclick="loadAdminData('doctors')">View Doctors</button>
        <button onclick="loadAdminData('feedbacks')">View Feedback</button>
        <button onclick="logout()">Logout</button>
      </nav>
      <div id="adminContent" class="card"></div>
    </div>
  </div>

  <script>
    const users = JSON.parse(localStorage.getItem('users') || '[]');
    const feedbacks = JSON.parse(localStorage.getItem('feedbacks') || '[]');
    const histories = JSON.parse(localStorage.getItem('histories') || '[]');

    function esc(str) {
      return str.replace(/[&<>"]/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
    }

    function switchView(viewId) {
      document.querySelectorAll(".container > div").forEach(div => div.classList.add("hidden"));
      document.getElementById(viewId).classList.remove("hidden");
    }

    function login() {
      const username = loginUsername.value;
      const password = loginPassword.value;
      const role = loginRole.value;
      const user = users.find(u => u.username === username && u.password === password && u.role === role);
      if (user) {
        localStorage.setItem('currentUser', JSON.stringify(user));
        loadUserView(user);
      } else {
        alert("Invalid credentials");
      }
    }

    function register() {
      const username = regUsername.value;
      const password = regPassword.value;
      const role = regRole.value;
      if (!username || !password) return alert("Please fill all fields");
      if (users.find(u => u.username === username)) return alert("Username already exists");
      users.push({ username, password, role });
      localStorage.setItem('users', JSON.stringify(users));
      alert("Registered successfully. Please login.");
      switchView('loginView');
    }

    function loadUserView(user) {
      if (user.role === 'user') {
        userWelcome.textContent = user.username;
        switchView('userView');
        switchUserSection('predict');
      } else if (user.role === 'doctor') {
        docWelcome.textContent = user.username;
        switchView('doctorView');
        switchDoctorSection('patients');
        loadPatientHistory();
      } else {
        switchView('adminView');
      }
    }

    function logout() {
      localStorage.removeItem('currentUser');
      switchView('loginView');
    }

    function switchUserSection(id) {
      document.querySelectorAll('#userView .card').forEach(div => div.classList.add('hidden'));
      document.getElementById(id).classList.remove('hidden');
    }

    function switchDoctorSection(id) {
      document.querySelectorAll('#doctorView .card').forEach(div => div.classList.add('hidden'));
      document.getElementById(id).classList.remove('hidden');
    }

    function predictDisease() {
      const symptoms = document.getElementById('symptoms').value;
      if (!symptoms.trim()) return alert("Enter symptoms");
      const result = `Based on symptoms: "${esc(symptoms)}", predicted disease: Fever.`;
      document.getElementById('predictionResult').textContent = result;
      const user = JSON.parse(localStorage.getItem('currentUser'));
      histories.push({ user: user.username, symptoms });
      localStorage.setItem('histories', JSON.stringify(histories));
    }

    function addReminder() {
      const text = reminderText.value;
      const time = reminderTime.value;
      const li = document.createElement('li');
      li.textContent = `${text} at ${time}`;
      reminderList.appendChild(li);
    }

    function submitFeedback() {
      const feedback = feedbackText.value;
      const user = JSON.parse(localStorage.getItem('currentUser'));
      feedbacks.push({ user: user.username, feedback });
      localStorage.setItem('feedbacks', JSON.stringify(feedbacks));
      alert("Feedback submitted");
    }

    function loadPatientHistory() {
      patientHistoryList.innerHTML = '';
      histories.forEach(h => {
        const li = document.createElement('li');
        li.textContent = `${h.user} reported: ${h.symptoms}`;
        patientHistoryList.appendChild(li);
      });
    }

    function loadAdminData(type) {
      let content = "";
      if (type === 'users') {
        content = users.filter(u => u.role === 'user').map(u => `<p>User: ${esc(u.username)}</p>`).join('');
      } else if (type === 'doctors') {
        content = users.filter(u => u.role === 'doctor').map(u => `<p>Doctor: ${esc(u.username)}</p>`).join('');
      } else if (type === 'feedbacks') {
        content = feedbacks.map(f => `<p>${esc(f.user)}: ${esc(f.feedback)}</p>`).join('');
      }
      document.getElementById('adminContent').innerHTML = content;
    }

    // Auto login if session exists
    const existing = localStorage.getItem('currentUser');
    if (existing) loadUserView(JSON.parse(existing));
  </script>
</body>
</html>
