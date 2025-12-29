# 💰 Offline-First Budget Tracker

A high-performance personal finance application built with Flutter, demonstrating **Offline-First** architecture and **NoSQL** local persistence.

The app allows users to track expenses and income without an internet connection, visualize spending habits via interactive charts, and filter transactions by category.

## 📱 Features

* **Offline-First:** Uses [Isar Database](https://isar.dev) for incredibly fast, synchronous local storage. Data is always available, ensuring zero latency.
* **Clean Architecture:** strictly separates the codebase into **Domain**, **Data**, and **Presentation** layers to ensure testability and scalability.
* **Data Visualization:** Interactive weekly spending bars using `fl_chart`.
* **Smart Filtering:** Filter transactions dynamically by category without database re-queries.
* **State Management:** Uses `Provider` with Dependency Injection (`get_it`) for decoupled logic.
* **UX Details:** Swipe-to-delete with confirmation dialogs and "Undo" snackbars.

## 🛠 Tech Stack

* **Framework:** Flutter (Dart 3)
* **Database:** Isar (NoSQL)
* **State Management:** Provider
* **DI:** GetIt
* **Charts:** fl_chart
* **Architecture:** Clean Architecture + Repository Pattern

## 📂 Project Structure

This project follows a feature-first Clean Architecture approach:

```text
lib/
├── core/                  # Shared utilities (DI, Themes)
└── features/
    ├── dashboard/         # Logic for the Visualization/Charts
    └── transactions/      # Logic for Data Persistence (CRUD)
        ├── data/          # Isar Models & Repository Implementation
        ├── domain/        # Pure Entities & Repository Interfaces
        └── presentation/  # UI, Widgets, and Provider Logic# budgettracker
