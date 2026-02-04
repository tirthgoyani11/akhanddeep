# Akhanddeep solar App - Complete Implementation Plan

## Project Overview

**Project Name:** Solar System Quotation App  
**Platform:** Flutter (Android & iOS)  
**Student ID:** 23IT059  
**Course:** IT366_MAD  

### Application Purpose
A comprehensive mobile application for solar installation companies and sales executives to generate accurate solar power system quotations with automated calculations, subsidy application, and PDF generation.

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Technology Stack](#technology-stack)
3. [Database Schema](#database-schema)
4. [Project Structure](#project-structure)
5. [Feature Implementation Plan](#feature-implementation-plan)
6. [Development Phases](#development-phases)
7. [API Integration](#api-integration)
8. [Security Implementation](#security-implementation)
9. [Testing Strategy](#testing-strategy)
10. [Deployment Plan](#deployment-plan)

---

## Architecture Overview

### Design Pattern: Clean Architecture + MVVM

```
┌─────────────────────────────────────────────────────────────┐
│                     Presentation Layer                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Screens    │  │   Widgets    │  │  ViewModels  │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                      Business Logic Layer                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │  Use Cases   │  │  Repositories│  │   Services   │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                        Data Layer                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │  Local DB    │  │  Remote API  │  │  Models      │     │
│  │  (SQLite)    │  │  (Firebase)  │  │              │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
```

### Key Architectural Principles

1. **Separation of Concerns**: Each layer handles specific responsibilities
2. **Dependency Injection**: Using GetIt for service location
3. **State Management**: Provider/Riverpod for reactive state management
4. **Repository Pattern**: Abstracts data sources
5. **SOLID Principles**: Maintainable and scalable code

---

## Technology Stack

### Core Framework
- **Flutter SDK**: 3.19.0 or higher
- **Dart**: 3.3.0 or higher

### State Management
- **Provider**: 6.1.1 (Primary state management)
- **flutter_bloc**: 8.1.3 (Alternative for complex flows)

### Database & Storage
- **sqflite**: 2.3.0 (Local SQLite database)
- **shared_preferences**: 2.2.2 (Simple key-value storage)
- **hive**: 2.2.3 (Fast local storage for cache)

### Authentication & Backend
- **firebase_core**: 2.24.2
- **firebase_auth**: 4.16.0
- **cloud_firestore**: 4.14.0 (Optional cloud sync)

### PDF Generation
- **pdf**: 3.10.7 (PDF creation)
- **printing**: 5.11.1 (PDF preview & printing)
- **path_provider**: 2.1.2 (File system access)

### UI Components
- **flutter_svg**: 2.0.9
- **cached_network_image**: 3.3.1
- **shimmer**: 3.0.0 (Loading placeholders)
- **flutter_slidable**: 3.0.1 (Swipeable list items)

### Forms & Validation
- **flutter_form_builder**: 9.1.1
- **form_builder_validators**: 9.1.0

### Utilities
- **intl**: 0.18.1 (Internationalization & date formatting)
- **dio**: 5.4.0 (HTTP client)
- **get_it**: 7.6.4 (Dependency injection)
- **logger**: 2.0.2+ (Logging)
- **connectivity_plus**: 5.0.2 (Network status)

### Development Tools
- **flutter_launcher_icons**: 0.13.1
- **flutter_native_splash**: 2.3.8
- **build_runner**: 2.4.7
- **json_serializable**: 6.7.1

---

## Database Schema

### SQLite Database Structure

#### 1. Users Table
```sql
CREATE TABLE users (
    id TEXT PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    name TEXT NOT NULL,
    company_name TEXT,
    phone TEXT,
    address TEXT,
    profile_image TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    is_synced INTEGER DEFAULT 0
);
```

#### 2. Customers Table
```sql
CREATE TABLE customers (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    name TEXT NOT NULL,
    email TEXT,
    phone TEXT NOT NULL,
    address TEXT NOT NULL,
    property_type TEXT NOT NULL, -- Residential/Commercial
    city TEXT,
    state TEXT,
    pincode TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE INDEX idx_customers_user_id ON customers(user_id);
CREATE INDEX idx_customers_created_at ON customers(created_at);
```

#### 3. Quotations Table
```sql
CREATE TABLE quotations (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    customer_id TEXT NOT NULL,
    quotation_number TEXT UNIQUE NOT NULL,
    
    -- Electricity Data
    monthly_bill REAL NOT NULL,
    monthly_units REAL NOT NULL,
    units_per_kwh REAL NOT NULL,
    
    -- System Calculation
    recommended_system_size REAL NOT NULL, -- in kW
    daily_generation_expected REAL NOT NULL, -- in units
    
    -- Component Selection
    panel_id TEXT NOT NULL,
    panel_brand TEXT NOT NULL,
    panel_wattage INTEGER NOT NULL,
    panel_quantity INTEGER NOT NULL,
    panel_unit_price REAL NOT NULL,
    
    inverter_id TEXT NOT NULL,
    inverter_brand TEXT NOT NULL,
    inverter_capacity REAL NOT NULL,
    inverter_type TEXT NOT NULL, -- On-grid/Off-grid/Hybrid
    inverter_unit_price REAL NOT NULL,
    
    -- Cost Breakdown
    panel_cost REAL NOT NULL,
    inverter_cost REAL NOT NULL,
    structure_cost REAL NOT NULL,
    installation_cost REAL NOT NULL,
    other_costs REAL NOT NULL,
    total_system_cost REAL NOT NULL,
    
    -- Subsidy & Savings
    subsidy_percentage REAL NOT NULL,
    subsidy_amount REAL NOT NULL,
    final_payable_amount REAL NOT NULL,
    
    -- Savings Calculation
    monthly_savings REAL NOT NULL,
    yearly_savings REAL NOT NULL,
    payback_period_years REAL NOT NULL,
    
    -- Metadata
    status TEXT DEFAULT 'draft', -- draft/sent/approved/rejected
    pdf_path TEXT,
    notes TEXT,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
    FOREIGN KEY (panel_id) REFERENCES solar_panels(id),
    FOREIGN KEY (inverter_id) REFERENCES inverters(id)
);

CREATE INDEX idx_quotations_user_id ON quotations(user_id);
CREATE INDEX idx_quotations_customer_id ON quotations(customer_id);
CREATE INDEX idx_quotations_status ON quotations(status);
CREATE INDEX idx_quotations_created_at ON quotations(created_at);
CREATE INDEX idx_quotations_number ON quotations(quotation_number);
```

#### 4. Solar Panels Table (Master Data)
```sql
CREATE TABLE solar_panels (
    id TEXT PRIMARY KEY,
    brand TEXT NOT NULL,
    model TEXT NOT NULL,
    wattage INTEGER NOT NULL,
    efficiency REAL NOT NULL, -- percentage
    technology TEXT NOT NULL, -- Monocrystalline/Polycrystalline
    warranty_years INTEGER NOT NULL,
    unit_price REAL NOT NULL,
    is_active INTEGER DEFAULT 1,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);

CREATE INDEX idx_panels_wattage ON solar_panels(wattage);
CREATE INDEX idx_panels_brand ON solar_panels(brand);
```

#### 5. Inverters Table (Master Data)
```sql
CREATE TABLE inverters (
    id TEXT PRIMARY KEY,
    brand TEXT NOT NULL,
    model TEXT NOT NULL,
    capacity REAL NOT NULL, -- in kW
    type TEXT NOT NULL, -- On-grid/Off-grid/Hybrid
    phases INTEGER NOT NULL, -- 1 or 3
    efficiency REAL NOT NULL, -- percentage
    warranty_years INTEGER NOT NULL,
    unit_price REAL NOT NULL,
    is_active INTEGER DEFAULT 1,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);

CREATE INDEX idx_inverters_capacity ON inverters(capacity);
CREATE INDEX idx_inverters_type ON inverters(type);
```

#### 6. Settings Table
```sql
CREATE TABLE settings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    key TEXT NOT NULL,
    value TEXT NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE(user_id, key)
);
```

#### 7. Subsidy Rules Table
```sql
CREATE TABLE subsidy_rules (
    id TEXT PRIMARY KEY,
    state TEXT NOT NULL,
    system_size_min REAL NOT NULL,
    system_size_max REAL NOT NULL,
    subsidy_percentage REAL NOT NULL,
    subsidy_amount_cap REAL, -- Maximum subsidy amount
    property_type TEXT, -- Residential/Commercial/Both
    is_active INTEGER DEFAULT 1,
    effective_from INTEGER NOT NULL,
    effective_to INTEGER,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);

CREATE INDEX idx_subsidy_state ON subsidy_rules(state);
```

#### 8. PDF History Table
```sql
CREATE TABLE pdf_history (
    id TEXT PRIMARY KEY,
    quotation_id TEXT NOT NULL,
    file_path TEXT NOT NULL,
    file_size INTEGER NOT NULL,
    generated_at INTEGER NOT NULL,
    shared_via TEXT, -- Email/WhatsApp/Other
    FOREIGN KEY (quotation_id) REFERENCES quotations(id) ON DELETE CASCADE
);
```

### Database Relationships Diagram

```
users (1) ──────────< (M) customers
  │
  │
  └──────────< (M) quotations ──────> (1) customers
                     │
                     ├──────> (1) solar_panels
                     │
                     └──────> (1) inverters
```

---

## Project Structure

```
lib/
├── main.dart
├── app.dart
│
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   ├── database_constants.dart
│   │   ├── route_constants.dart
│   │   └── string_constants.dart
│   │
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   └── text_styles.dart
│   │
│   ├── utils/
│   │   ├── validators.dart
│   │   ├── formatters.dart
│   │   ├── calculator.dart
│   │   └── date_utils.dart
│   │
│   ├── errors/
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   │
│   └── network/
│       ├── network_info.dart
│       └── api_client.dart
│
├── data/
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── customer_model.dart
│   │   ├── quotation_model.dart
│   │   ├── solar_panel_model.dart
│   │   ├── inverter_model.dart
│   │   └── subsidy_rule_model.dart
│   │
│   ├── datasources/
│   │   ├── local/
│   │   │   ├── database_helper.dart
│   │   │   ├── user_local_datasource.dart
│   │   │   ├── customer_local_datasource.dart
│   │   │   ├── quotation_local_datasource.dart
│   │   │   └── master_data_local_datasource.dart
│   │   │
│   │   └── remote/
│   │       ├── auth_remote_datasource.dart
│   │       └── quotation_remote_datasource.dart
│   │
│   └── repositories/
│       ├── user_repository_impl.dart
│       ├── customer_repository_impl.dart
│       ├── quotation_repository_impl.dart
│       └── master_data_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   ├── user.dart
│   │   ├── customer.dart
│   │   ├── quotation.dart
│   │   ├── solar_panel.dart
│   │   └── inverter.dart
│   │
│   ├── repositories/
│   │   ├── user_repository.dart
│   │   ├── customer_repository.dart
│   │   ├── quotation_repository.dart
│   │   └── master_data_repository.dart
│   │
│   └── usecases/
│       ├── auth/
│       │   ├── login_usecase.dart
│       │   ├── register_usecase.dart
│       │   └── logout_usecase.dart
│       │
│       ├── customer/
│       │   ├── create_customer_usecase.dart
│       │   ├── get_customers_usecase.dart
│       │   └── update_customer_usecase.dart
│       │
│       └── quotation/
│           ├── calculate_system_size_usecase.dart
│           ├── create_quotation_usecase.dart
│           ├── generate_pdf_usecase.dart
│           └── get_quotations_usecase.dart
│
├── presentation/
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── customer_provider.dart
│   │   ├── quotation_provider.dart
│   │   └── theme_provider.dart
│   │
│   ├── screens/
│   │   ├── splash/
│   │   │   └── splash_screen.dart
│   │   │
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   └── register_screen.dart
│   │   │
│   │   ├── home/
│   │   │   ├── home_screen.dart
│   │   │   └── widgets/
│   │   │       ├── dashboard_card.dart
│   │   │       └── recent_quotations_list.dart
│   │   │
│   │   ├── customer/
│   │   │   ├── customer_details_screen.dart
│   │   │   ├── customer_list_screen.dart
│   │   │   └── widgets/
│   │   │       └── customer_form.dart
│   │   │
│   │   ├── quotation/
│   │   │   ├── electricity_bill_input_screen.dart
│   │   │   ├── system_calculation_screen.dart
│   │   │   ├── panel_selection_screen.dart
│   │   │   ├── inverter_selection_screen.dart
│   │   │   ├── cost_estimation_screen.dart
│   │   │   ├── quotation_preview_screen.dart
│   │   │   └── widgets/
│   │   │       ├── calculation_card.dart
│   │   │       ├── component_card.dart
│   │   │       └── cost_breakdown_widget.dart
│   │   │
│   │   ├── pdf/
│   │   │   └── pdf_generation_screen.dart
│   │   │
│   │   └── profile/
│   │       ├── profile_screen.dart
│   │       └── settings_screen.dart
│   │
│   └── widgets/
│       ├── common/
│       │   ├── custom_button.dart
│       │   ├── custom_text_field.dart
│       │   ├── loading_indicator.dart
│       │   └── error_widget.dart
│       │
│       └── navigation/
│           └── bottom_nav_bar.dart
│
├── routes/
│   ├── app_router.dart
│   └── route_generator.dart
│
└── injection_container.dart
```

---

## Feature Implementation Plan

### Phase 1: Foundation & Setup (Week 1-2)

#### 1.1 Project Initialization

**pubspec.yaml**
```yaml
name: solar_quotation_app
description: A comprehensive solar system quotation app
version: 1.0.0+1

environment:
  sdk: '>=3.3.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  provider: ^6.1.1
  
  # Database
  sqflite: ^2.3.0
  path_provider: ^2.1.2
  
  # Authentication
  firebase_core: ^2.24.2
  firebase_auth: ^4.16.0
  
  # PDF Generation
  pdf: ^3.10.7
  printing: ^5.11.1
  
  # Forms & Validation
  flutter_form_builder: ^9.1.1
  form_builder_validators: ^9.1.0
  
  # Utilities
  intl: ^0.18.1
  get_it: ^7.6.4
  uuid: ^4.2.2
  logger: ^2.0.2
  
  # UI
  flutter_svg: ^2.0.9
  shimmer: ^3.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
  flutter_launcher_icons: ^0.13.1
  flutter_native_splash: ^2.3.8
```

#### 1.2 Database Helper Implementation

```dart
// lib/data/datasources/local/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'solar_quotation.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    // Create all tables
    await _createUsersTable(db);
    await _createCustomersTable(db);
    await _createQuotationsTable(db);
    await _createSolarPanelsTable(db);
    await _createInvertersTable(db);
    await _createSubsidyRulesTable(db);
    await _createSettingsTable(db);
    await _createPdfHistoryTable(db);
    
    // Insert default master data
    await _insertDefaultMasterData(db);
  }
  
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades
  }
  
  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        company_name TEXT,
        phone TEXT,
        address TEXT,
        profile_image TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        is_synced INTEGER DEFAULT 0
      )
    ''');
  }
  
  Future<void> _createCustomersTable(Database db) async {
    await db.execute('''
      CREATE TABLE customers (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        name TEXT NOT NULL,
        email TEXT,
        phone TEXT NOT NULL,
        address TEXT NOT NULL,
        property_type TEXT NOT NULL,
        city TEXT,
        state TEXT,
        pincode TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
    
    await db.execute('CREATE INDEX idx_customers_user_id ON customers(user_id)');
    await db.execute('CREATE INDEX idx_customers_created_at ON customers(created_at)');
  }
  
  Future<void> _createQuotationsTable(Database db) async {
    await db.execute('''
      CREATE TABLE quotations (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        customer_id TEXT NOT NULL,
        quotation_number TEXT UNIQUE NOT NULL,
        monthly_bill REAL NOT NULL,
        monthly_units REAL NOT NULL,
        units_per_kwh REAL NOT NULL,
        recommended_system_size REAL NOT NULL,
        daily_generation_expected REAL NOT NULL,
        panel_id TEXT NOT NULL,
        panel_brand TEXT NOT NULL,
        panel_wattage INTEGER NOT NULL,
        panel_quantity INTEGER NOT NULL,
        panel_unit_price REAL NOT NULL,
        inverter_id TEXT NOT NULL,
        inverter_brand TEXT NOT NULL,
        inverter_capacity REAL NOT NULL,
        inverter_type TEXT NOT NULL,
        inverter_unit_price REAL NOT NULL,
        panel_cost REAL NOT NULL,
        inverter_cost REAL NOT NULL,
        structure_cost REAL NOT NULL,
        installation_cost REAL NOT NULL,
        other_costs REAL NOT NULL,
        total_system_cost REAL NOT NULL,
        subsidy_percentage REAL NOT NULL,
        subsidy_amount REAL NOT NULL,
        final_payable_amount REAL NOT NULL,
        monthly_savings REAL NOT NULL,
        yearly_savings REAL NOT NULL,
        payback_period_years REAL NOT NULL,
        status TEXT DEFAULT 'draft',
        pdf_path TEXT,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
      )
    ''');
    
    await db.execute('CREATE INDEX idx_quotations_user_id ON quotations(user_id)');
    await db.execute('CREATE INDEX idx_quotations_customer_id ON quotations(customer_id)');
    await db.execute('CREATE INDEX idx_quotations_status ON quotations(status)');
  }
  
  Future<void> _createSolarPanelsTable(Database db) async {
    await db.execute('''
      CREATE TABLE solar_panels (
        id TEXT PRIMARY KEY,
        brand TEXT NOT NULL,
        model TEXT NOT NULL,
        wattage INTEGER NOT NULL,
        efficiency REAL NOT NULL,
        technology TEXT NOT NULL,
        warranty_years INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        is_active INTEGER DEFAULT 1,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
  }
  
  Future<void> _createInvertersTable(Database db) async {
    await db.execute('''
      CREATE TABLE inverters (
        id TEXT PRIMARY KEY,
        brand TEXT NOT NULL,
        model TEXT NOT NULL,
        capacity REAL NOT NULL,
        type TEXT NOT NULL,
        phases INTEGER NOT NULL,
        efficiency REAL NOT NULL,
        warranty_years INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        is_active INTEGER DEFAULT 1,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
  }
  
  Future<void> _createSubsidyRulesTable(Database db) async {
    await db.execute('''
      CREATE TABLE subsidy_rules (
        id TEXT PRIMARY KEY,
        state TEXT NOT NULL,
        system_size_min REAL NOT NULL,
        system_size_max REAL NOT NULL,
        subsidy_percentage REAL NOT NULL,
        subsidy_amount_cap REAL,
        property_type TEXT,
        is_active INTEGER DEFAULT 1,
        effective_from INTEGER NOT NULL,
        effective_to INTEGER,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
  }
  
  Future<void> _createSettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        key TEXT NOT NULL,
        value TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        UNIQUE(user_id, key)
      )
    ''');
  }
  
  Future<void> _createPdfHistoryTable(Database db) async {
    await db.execute('''
      CREATE TABLE pdf_history (
        id TEXT PRIMARY KEY,
        quotation_id TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_size INTEGER NOT NULL,
        generated_at INTEGER NOT NULL,
        shared_via TEXT,
        FOREIGN KEY (quotation_id) REFERENCES quotations(id) ON DELETE CASCADE
      )
    ''');
  }
  
  Future<void> _insertDefaultMasterData(Database db) async {
    // Insert sample solar panels
    final now = DateTime.now().millisecondsSinceEpoch;
    
    await db.insert('solar_panels', {
      'id': 'panel_1',
      'brand': 'Tata Power Solar',
      'model': 'TP540M-72H',
      'wattage': 540,
      'efficiency': 20.8,
      'technology': 'Monocrystalline',
      'warranty_years': 25,
      'unit_price': 18000.0,
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });
    
    await db.insert('solar_panels', {
      'id': 'panel_2',
      'brand': 'Waaree',
      'model': 'WSP-535-72H',
      'wattage': 535,
      'efficiency': 20.5,
      'technology': 'Monocrystalline',
      'warranty_years': 25,
      'unit_price': 17500.0,
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });
    
    // Insert sample inverters
    await db.insert('inverters', {
      'id': 'inverter_1',
      'brand': 'Fronius',
      'model': 'Primo 3.0-1',
      'capacity': 3.0,
      'type': 'On-grid',
      'phases': 1,
      'efficiency': 96.8,
      'warranty_years': 5,
      'unit_price': 45000.0,
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });
    
    await db.insert('inverters', {
      'id': 'inverter_2',
      'brand': 'Sungrow',
      'model': 'SG3.0RT',
      'capacity': 3.0,
      'type': 'On-grid',
      'phases': 1,
      'efficiency': 97.6,
      'warranty_years': 5,
      'unit_price': 42000.0,
      'is_active': 1,
      'created_at': now,
      'updated_at': now,
    });
  }
}
```

---

## Solar System Calculator

```dart
// lib/core/utils/calculator.dart
import 'dart:math';

class SolarSystemCalculator {
  // Constants
  static const double PEAK_SUN_HOURS = 5.0;
  static const double SYSTEM_EFFICIENCY = 0.85;
  static const double AVERAGE_COST_PER_WATT = 40.0;
  
  /// Calculate recommended system size based on monthly consumption
  static double calculateSystemSize({
    required double monthlyUnits,
    double peakSunHours = PEAK_SUN_HOURS,
    double systemEfficiency = SYSTEM_EFFICIENCY,
  }) {
    final dailyUnits = monthlyUnits / 30;
    final systemSizeKw = dailyUnits / (peakSunHours * systemEfficiency);
    return (systemSizeKw * 2).round() / 2;
  }
  
  /// Calculate daily generation expected
  static double calculateDailyGeneration({
    required double systemSizeKw,
    double peakSunHours = PEAK_SUN_HOURS,
    double systemEfficiency = SYSTEM_EFFICIENCY,
  }) {
    return systemSizeKw * peakSunHours * systemEfficiency;
  }
  
  /// Calculate number of panels required
  static int calculatePanelQuantity({
    required double systemSizeKw,
    required int panelWattage,
  }) {
    final systemSizeWatt = systemSizeKw * 1000;
    return (systemSizeWatt / panelWattage).ceil();
  }
  
  /// Calculate subsidy based on rules
  static SubsidyCalculation calculateSubsidy({
    required double systemSizeKw,
    required double totalCost,
    required String propertyType,
  }) {
    if (propertyType.toLowerCase() == 'residential') {
      if (systemSizeKw <= 3.0) {
        final subsidyAmount = systemSizeKw * 18000;
        return SubsidyCalculation(
          percentage: (subsidyAmount / totalCost) * 100,
          amount: subsidyAmount,
          description: 'Central Govt. Subsidy (Up to 3 kW)',
        );
      } else if (systemSizeKw <= 10.0) {
        final subsidyAmount = (3 * 18000) + ((systemSizeKw - 3) * 9000);
        return SubsidyCalculation(
          percentage: (subsidyAmount / totalCost) * 100,
          amount: subsidyAmount,
          description: 'Central Govt. Subsidy (Above 3 kW)',
        );
      }
    }
    
    return SubsidyCalculation(
      percentage: 0,
      amount: 0,
      description: 'No subsidy applicable',
    );
  }
  
  /// Calculate savings and payback period
  static SavingsCalculation calculateSavings({
    required double systemSizeKw,
    required double monthlyBill,
    required double finalPayableAmount,
    double electricityCostPerUnit = 7.0,
  }) {
    final dailyGeneration = calculateDailyGeneration(systemSizeKw: systemSizeKw);
    final monthlyGeneration = dailyGeneration * 30;
    final monthlySavings = monthlyGeneration * electricityCostPerUnit;
    final yearlySavings = monthlySavings * 12;
    final paybackPeriodYears = finalPayableAmount / yearlySavings;
    
    return SavingsCalculation(
      monthlySavings: monthlySavings,
      yearlySavings: yearlySavings,
      paybackPeriodYears: paybackPeriodYears,
    );
  }
  
  /// Calculate total system cost
  static CostBreakdown calculateSystemCost({
    required int panelQuantity,
    required double panelUnitPrice,
    required double inverterUnitPrice,
    required double systemSizeKw,
  }) {
    final panelCost = panelQuantity * panelUnitPrice;
    final inverterCost = inverterUnitPrice;
    final structureCost = panelCost * 0.15;
    final installationCost = systemSizeKw * 5000;
    final subtotal = panelCost + inverterCost + structureCost + installationCost;
    final otherCosts = subtotal * 0.10;
    final totalCost = subtotal + otherCosts;
    
    return CostBreakdown(
      panelCost: panelCost,
      inverterCost: inverterCost,
      structureCost: structureCost,
      installationCost: installationCost,
      otherCosts: otherCosts,
      totalCost: totalCost,
    );
  }
}

class SubsidyCalculation {
  final double percentage;
  final double amount;
  final String description;
  
  SubsidyCalculation({
    required this.percentage,
    required this.amount,
    required this.description,
  });
}

class SavingsCalculation {
  final double monthlySavings;
  final double yearlySavings;
  final double paybackPeriodYears;
  
  SavingsCalculation({
    required this.monthlySavings,
    required this.yearlySavings,
    required this.paybackPeriodYears,
  });
}

class CostBreakdown {
  final double panelCost;
  final double inverterCost;
  final double structureCost;
  final double installationCost;
  final double otherCosts;
  final double totalCost;
  
  CostBreakdown({
    required this.panelCost,
    required this.inverterCost,
    required this.structureCost,
    required this.installationCost,
    required this.otherCosts,
    required this.totalCost,
  });
}
```

---

## Development Phases

### Week 1-2: Project Setup & Foundation
- [ ] Initialize Flutter project
- [ ] Setup dependency injection
- [ ] Configure database
- [ ] Create base theme
- [ ] Setup routing
- [ ] Create reusable widgets

### Week 3-4: Authentication
- [ ] Registration flow
- [ ] Login flow
- [ ] Profile screen
- [ ] Logout functionality

### Week 5-6: Customer Management
- [ ] Customer model & repository
- [ ] Customer details form
- [ ] Customer list view
- [ ] CRUD operations

### Week 7-8: Quotation Flow - Part 1
- [ ] Electricity bill input
- [ ] System size calculation
- [ ] Display recommendations

### Week 9-10: Quotation Flow - Part 2
- [ ] Panel selection
- [ ] Inverter selection
- [ ] Component comparison

### Week 11-12: Cost Calculation
- [ ] Cost breakdown
- [ ] Apply subsidy
- [ ] Calculate savings
- [ ] Display ROI

### Week 13-14: PDF Generation
- [ ] PDF generation
- [ ] Quotation template
- [ ] Preview functionality
- [ ] Share options

### Week 15: Testing
- [ ] Unit testing
- [ ] Integration testing
- [ ] Bug fixes

### Week 16: Deployment
- [ ] App icon & splash
- [ ] Final polish
- [ ] Build APK
- [ ] Testing

---

## Testing Strategy

### Unit Tests
```dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SolarSystemCalculator', () {
    test('calculates correct system size', () {
      final size = SolarSystemCalculator.calculateSystemSize(
        monthlyUnits: 300,
      );
      expect(size, greaterThan(2.0));
    });
  });
}
```

---

## Deployment Plan

### Build Commands
```bash
# Clean
flutter clean

# Get dependencies
flutter pub get

# Build APK
flutter build apk --release

# Build App Bundle
flutter build appbundle --release
```

---

## Timeline Summary
- **Total Development**: 16 weeks
- **Testing**: 2 weeks
- **Deployment**: 1 week
- **Total**: 19 weeks

---

**END OF DOCUMENT**
