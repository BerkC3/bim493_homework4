# Product Lookup (BIM493 – Assignment #4)

| Name Surname | Number |
|---|---|
| Berk Cüce | 29917851574 |

A Flutter app for finding store products by barcode. Products can be added, edited and deleted, and they are stored in a local SQLite database, so they are still there after the app is closed.

## Running

Built with Flutter 3.50.1 (stable).

```bash
flutter pub get
flutter run            # with an Android emulator or device connected
flutter test           # unit + widget tests
```

`sqflite` does not support web, so the app cannot be run in Chrome.

## Project structure

```
lib/
├── main.dart                            # App, theme, provider setup
├── models/
│   └── product.dart                     # Product + price calculation
├── data/
│   ├── product_repository.dart          # repository interface
│   └── sqflite_product_repository.dart  # SQLite implementation
├── providers/
│   └── product_provider.dart            # product list, search, loading state
├── screens/
│   ├── home_screen.dart                 # search bar, product list, dialogs
│   └── product_form_screen.dart         # shared add/edit form
├── widgets/
│   └── product_views.dart               # card list (phone) and DataTable (wide)
└── utils/
    └── validators.dart                  # form validation
test/
├── fake_product_repository.dart         # in-memory repository for tests
├── validators_test.dart
└── widget_test.dart
```

## Database

One table, `ProductTable`:

| Column | Type | Rule |
|---|---|---|
| `BarcodeNo` | TEXT | primary key |
| `ProductName` | TEXT | not null |
| `Category` | TEXT | not null |
| `UnitPrice` | REAL | not null, not negative |
| `TaxRate` | INTEGER | not null, 0–100 |
| `Price` | REAL | not null, calculated from unit price and tax rate |
| `StockInfo` | INTEGER | optional, not negative |

## Where each requirement is implemented

| Requirement | Implementation |
|---|---|
| **Data model and data access layer** | `Product`, `ProductRepository`, `SqfliteProductRepository` |
| **Search** | `_search()` in `home_screen.dart` queries the database and shows only the matching product. *Show all* brings the full list back |
| **Product not found** | A dialog asks "Product not found. Would you like to add a new product?" and opens the form with the barcode filled in |
| **Add / Edit** | `ProductFormScreen` is used for both. The barcode is the primary key, so it cannot be changed while editing |
| **Delete** | Asks for confirmation first |
| **Persistence** | `sqflite` database file `products.db` |
| **UI refresh** | `ProductProvider` reloads the list after every add, update and delete |
| **Responsive UI** | Cards on narrow screens, a `DataTable` when the width is 840 px or more |

## Test checklist

| Case | Expected result | Checked with |
|---|---|---|
| Search an existing barcode | Only that product is listed | `widget_test.dart` |
| Search an unknown barcode | Dialog, then the add form | `widget_test.dart` |
| Duplicate barcode | "This barcode already exists", nothing is overwritten | `widget_test.dart` |
| Delete | Nothing is deleted on *Cancel* | `widget_test.dart` |
| Empty fields | Error message under each required field | `validators_test.dart` |
| Negative stock | "Stock cannot be negative" | `validators_test.dart` |
| Empty stock | Accepted, shown as "Not specified" | `validators_test.dart` |
| Price with a comma (`24,90`) | Accepted, same as `24.90` | `validators_test.dart` |
| Reopen the app | Products are still listed | by hand |
