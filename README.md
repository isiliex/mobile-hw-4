# Barcode Store

BIM 493 - Mobile Programming I, Assignment 4.

A Flutter app that finds the products of a store by barcode number and shows
their name, price and stock. Products can be added, edited and deleted, and
are stored on the device in a SQLite database.

## Features

- Search by barcode. If the product is found, only that product is shown,
  highlighted. If not, the app offers to add it.
- Add and edit products with the same validated form.
- Delete with a confirmation dialog.
- Price is calculated: `Price = UnitPrice + UnitPrice * TaxRate / 100`.
- Table on wide screens, cards on phones.

## Run

This project includes Android and iOS platform files. Use a stable Flutter SDK with Dart 3.14 or newer (the project configuration was created with Flutter 3.50.4). Android requires the Android SDK and an emulator or connected device; iOS requires macOS and Xcode.

```bash
flutter pub get
flutter devices
flutter run
```

## Test

```bash
flutter analyze
flutter test
```

## Structure

| Path | Responsibility |
| --- | --- |
| `lib/models/product.dart` | Product model and price calculation |
| `lib/data/app_database.dart` | Opens the database, creates `ProductTable` |
| `lib/data/product_dao.dart` | Create, read, update and delete queries |
| `lib/providers/product_provider.dart` | App state (Provider) |
| `lib/screens/home_screen.dart` | Main screen with search |
| `lib/screens/product_form_screen.dart` | Add and edit screen |
| `lib/widgets/product_grid.dart` | Responsive table / card list |
| `lib/utils/validators.dart` | Form validation rules |

## Database

`ProductTable`

| Column | Type | Rule |
| --- | --- | --- |
| BarcodeNo | TEXT | Primary key |
| ProductName | TEXT | Not null |
| Category | TEXT | Not null |
| UnitPrice | REAL | Not null, more than 0 |
| TaxRate | INTEGER | Not null, 0-100 |
| Price | REAL | Not null, including tax |
| StockInfo | INTEGER | Can be null, not negative |

## Team

| Full name | Student ID | Contribution |
| --- | --- | --- |
| Emre Çelik | 11923640488 | Product data model, barcode search, product listing, README |
| Işıl Edis | 39376419406 | Add/edit/delete product workflows, form validation, responsive product display, tests |


