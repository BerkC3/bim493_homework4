# BIM 493 - Assignment 4: Product Lookup

A Flutter app for finding store products by barcode. Products are kept in a
local SQLite database (`sqflite`), so they are still there after the app is
closed.

## Features

- Search by barcode; the list then shows only the matching product
- If the barcode is not found, the app offers to add it as a new product
- Add, edit and delete products (delete asks for confirmation)
- Price is calculated from unit price and tax rate
- Checks for empty fields, duplicate barcodes, negative stock and invalid prices
- Cards on phones, a `DataTable` on screens 840 px and wider

## Project structure

| Path | Content |
| --- | --- |
| `lib/models` | `Product` model |
| `lib/data` | Repository interface and its sqflite implementation |
| `lib/providers` | State management with `provider` |
| `lib/screens` | Main screen and the add/edit form |
| `lib/widgets` | Card list and table |
| `lib/utils` | Form validation |
| `test` | Unit and widget tests |

The database has one table, `ProductTable`: `BarcodeNo` (primary key),
`ProductName`, `Category`, `UnitPrice`, `TaxRate`, `Price` and `StockInfo`
(nullable).

## Running

```bash
flutter pub get
flutter run
```

Runs on Android, iOS and macOS. `sqflite` does not support web.

## Tests

```bash
flutter test
```
