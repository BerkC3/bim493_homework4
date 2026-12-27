import 'package:bim493_homework4/main.dart';
import 'package:bim493_homework4/models/product.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_product_repository.dart';

const _milk = Product(
  barcodeNo: '111',
  productName: 'Milk',
  category: 'Dairy',
  unitPrice: 30,
  taxRate: 1,
  price: 30.3,
  stockInfo: 5,
);

void main() {
  late FakeProductRepository repository;

  setUp(() async {
    repository = FakeProductRepository();
    await repository.insert(_milk);
  });

  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProductApp(repository: repository));
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String barcode) async {
    await tester.enterText(find.byType(TextField), barcode);
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, String label, String value) =>
      tester.enterText(find.widgetWithText(TextFormField, label), value);

  testWidgets('search shows the matching product', (tester) async {
    await openApp(tester);
    await search(tester, '111');
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('Showing the search result'), findsOneWidget);
  });

  testWidgets('unknown barcode leads to the add form', (tester) async {
    await openApp(tester);
    await search(tester, '222');
    expect(
      find.text('Product not found. Would you like to add a new product?'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Add product'));
    await tester.pumpAndSettle();
    await fill(tester, 'Product name', 'Bread');
    await fill(tester, 'Category', 'Bakery');
    await fill(tester, 'Unit price (TL, without tax)', '10');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Bread'), findsOneWidget);
    expect((await repository.findByBarcode('222'))!.price, 12);
  });

  testWidgets('duplicate barcode is refused', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Add product'));
    await tester.pumpAndSettle();
    await fill(tester, 'Barcode', '111');
    await fill(tester, 'Product name', 'Other');
    await fill(tester, 'Category', 'Other');
    await fill(tester, 'Unit price (TL, without tax)', '10');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('This barcode already exists'), findsOneWidget);
    expect((await repository.findByBarcode('111'))!.productName, 'Milk');
  });

  testWidgets('delete asks for confirmation', (tester) async {
    await openApp(tester);
    await tester.tap(find.widgetWithIcon(IconButton, Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsOneWidget);

    await tester.tap(find.widgetWithIcon(IconButton, Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsNothing);
  });
}
