module.exports = {
  apps: [
    {
      name: "vpa-backend",
      script: "server.js",
      watch: true,
      env: {
        NODE_ENV: "production",
        PORT: 3000,

        DB_HOST: "localhost",
        DB_PORT: 5432,
        DB_NAME: "vpa_construction",
        DB_USER: "admin",
        DB_PASSWORD: "28714ef2afae5e27be13bf7f1a00e58095e91f68976b41b22d02ecca08ecfe5c",

        JWT_SECRET: "vpaSuperSecret123!@#$%^&*()_+ABCDEFGHJKLWMNOP",
        USE_HTTPS: "false",

        FRONTEND_URL: "http://147.50.253.67"
      }
    }
  ]
};
