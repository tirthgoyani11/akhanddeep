import 'dart:async';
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
      version: 2,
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
    if (oldVersion < 2) {
      // Add new columns to quotations table for Phase 4
      // Note: inverter_unit_price already exists in original schema
      await db.execute('ALTER TABLE quotations ADD COLUMN customer_name TEXT DEFAULT ""');
      await db.execute('ALTER TABLE quotations ADD COLUMN panel_model TEXT DEFAULT ""');
      await db.execute('ALTER TABLE quotations ADD COLUMN inverter_model TEXT DEFAULT ""');
    }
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
        customer_name TEXT DEFAULT "",
        quotation_number TEXT UNIQUE NOT NULL,
        monthly_bill REAL NOT NULL,
        monthly_units REAL NOT NULL,
        units_per_kwh REAL NOT NULL,
        recommended_system_size REAL NOT NULL,
        daily_generation_expected REAL NOT NULL,
        panel_id TEXT NOT NULL,
        panel_brand TEXT NOT NULL,
        panel_model TEXT DEFAULT "",
        panel_wattage INTEGER NOT NULL,
        panel_quantity INTEGER NOT NULL,
        panel_unit_price REAL NOT NULL,
        panel_cost REAL NOT NULL,
        inverter_id TEXT NOT NULL,
        inverter_brand TEXT NOT NULL,
        inverter_model TEXT DEFAULT "",
        inverter_capacity REAL NOT NULL,
        inverter_type TEXT NOT NULL,
        inverter_unit_price REAL NOT NULL,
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
