FROM node:20

# กำหนด working directory
WORKDIR /app

# copy package.json และ lockfile (อยู่ใน Backend/api)
COPY api/package*.json ./

# ติดตั้ง dependencies
RUN npm install

# copy source code ทั้งหมดจาก Backend/api
COPY api ./

# ❗❗ บรรทัดนี้สำคัญ: คัดลอกไฟล์ .env จาก Host (Backend/) ไปที่ Container (/app) ❗❗
COPY .env .env

# สร้างโฟลเดอร์ uploads (กัน error ตอน container ยังไม่มีโฟลเดอร์นี้)
RUN mkdir -p /app/uploads/sites

# expose port
EXPOSE 3000

# start server
CMD ["node", "server.js"]