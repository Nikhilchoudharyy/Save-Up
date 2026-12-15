# 💰 SaveUp — Smart Expense Tracker & Savings Goals

A modern Flutter app that helps you **track expenses**, **set savings goals**, and **reach them faster** — with smart insights and a beautiful, intuitive UI.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-Firestore-FFCA28?logo=firebase)
![License](https://img.shields.io/badge/license-MIT-green)

## ✨ Features

- 🔐 **Firebase Auth** — Secure email/password sign-in
- 💸 **Expense Tracking** — Log expenses with categories, notes, and dates
- 📊 **Visual Dashboard** — Pie charts, category breakdowns, monthly stats
- 🎯 **Savings Goals** — Create goals with target amounts, deadlines, and emojis
- 💰 **Atomic Deposits** — Firestore transactions for safe deposit/withdraw operations
- 🤖 **Smart Insights** — AI-style coaching for spending habits and goal plans
- 🎉 **Confetti Celebration** — Fun animation when you complete a goal
- 🌙 **Dark Mode** — System-adaptive theming
- 📱 **Responsive UI** — Works on phones and tablets

## 📸 Screenshots

| Dashboard | Expenses | Goals | Goal Detail |
|-----------|----------|-------|-------------|
| ![Dashboard](screenshots/dashboard.png) | ![Expenses](screenshots/expenses.png) | ![Goals](screenshots/goals.png) | ![Goal](screenshots/goal.png) |

> 📌 Add your screenshots to a `screenshots/` folder.

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.x |
| Language | Dart |
| State Management | Riverpod 2.x |
| Backend | Firebase (Auth, Firestore) |
| Charts | fl_chart |
| Animations | flutter_animate, confetti |
| Typography | Google Fonts (Poppins) |

## 🏗️ Architecture

Feature-based clean architecture with repository pattern:
