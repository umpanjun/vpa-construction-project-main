const jwt = require("jsonwebtoken");

module.exports = function verifyToken(req, res, next) {
  try {
    let token;

    // 1️⃣ ลองอ่านจาก Cookie ก่อน
    if (req.cookies && req.cookies.token) {
      token = req.cookies.token;
      console.log("📌 Token from cookie:", token);
    }

    // 2️⃣ ถ้าไม่มีใน Cookie ลองอ่านจาก Authorization Header
    if (!token && req.headers.authorization) {
      const parts = req.headers.authorization.split(" ");
      if (parts.length === 2 && parts[0] === "Bearer") {
        token = parts[1];
        console.log("📌 Token from header:", token);
      }
    }

    // 3️⃣ ไม่มี token เลย → Unauthorized
    if (!token) {
      return res.status(401).json({ message: "No token provided" });
    }

    // 4️⃣ Verify token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded; // เก็บข้อมูล user ไว้ใช้ใน route
    next();

  } catch (err) {
    console.error("❌ Token verification failed:", err.message);
    return res.status(403).json({ message: "Invalid token" });
  }
};
