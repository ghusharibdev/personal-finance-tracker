# FinanceFlow - Personal Finance Tracker

FinanceFlow is a sleek and intelligent personal finance tracker designed to help you take control of your financial life. Built with **Flutter** and **Firebase**, it combines a modern UI with powerful features like AI-driven insights and real-time data synchronization.

## ✨ Key Features

- **📊 Comprehensive Dashboard**: Get an at-a-glance view of your total balance, recent transactions, and savings progress.
- **🤖 AI Finance Assistant**: Chat with an AI assistant to analyze your spending patterns, get saving tips, and ask questions like "How much did I spend on food this month?"
- **📈 Advanced Analytics**: Visualize your spending habits with beautiful category breakdowns and trend charts.
- **🎯 Goal Tracking**: Set, manage, and track progress toward your financial milestones.
- **💸 Transaction Management**: Easily add, search, filter, and sort your transactions with local and cloud search capabilities.
- **🔐 Secure Authentication**: Full user flow including Sign-up, Sign-in, and Password Reset powered by Firebase Auth.
- **☁️ Real-time Synchronization**: Your data is always up-to-date across devices via Google Firestore.

## 🛠️ Tech Stack

- **Frontend**: Flutter (3.x)
- **Backend**: Firebase (Authentication, Firestore)
- **State Management**: Stateful Widgets & Streams
- **Styling**: Google Fonts (Inter), Custom UI Components
- **AI Integration**: Custom Finance AI Proxy API

## 📂 Project Structure

The project follows a modular, feature-based architecture for maximum maintainability:

```text
lib/
├── core/
│   ├── models/      # Unified data models (Transaction, UserProfile, etc.)
│   └── services/    # Business logic (Auth, AI, Transaction, Analytics)
├── features/
│   ├── auth/        # Authentication screens and wrapper
│   ├── chat/        # AI Assistant interface
│   ├── dashboard/   # Main overview screen
│   ├── analytics/   # Financial trends and charts
│   ├── goals/       # Savings goal management
│   ├── navigation/  # App shell and bottom navigation
│   └── transactions/# Transaction history and filters
└── main.dart        # Essential entry point
