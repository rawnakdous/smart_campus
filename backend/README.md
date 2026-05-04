# SmartCampus Backend

Node.js, Express, JWT, and MySQL backend for the existing Flutter app.

## Setup

```bash
cd backend
npm install
copy .env.example .env
```

Update `.env` with your MySQL credentials and a long `JWT_SECRET`.

## Database

Run this from MySQL Workbench, the VS Code MySQL extension, or `mysql` CLI:

```sql
SOURCE C:/Users/ISSER TECH/smart_campus/backend/database/schema.sql;
```

Seeded login:

- Email: `student@university.edu`
- Password: `password123`

## Run

```bash
npm run dev
```

The API listens on `http://0.0.0.0:3000`.

## Main Endpoints

- `POST /api/auth/signup`
- `POST /api/auth/login`
- `GET /api/auth/me`
- `GET /api/campus`
- CRUD: `/api/announcements`
- CRUD: `/api/events`
- CRUD: `/api/timetable`
- `PATCH /api/announcements/:id/pin`
- `PATCH /api/events/:id/registration`
