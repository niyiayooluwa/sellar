import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:sellar/models/product.dart';
import 'package:sellar/models/sale.dart';
import 'package:sellar/services/data_service.dart';

class LogSaleScreen extends HookWidget {
  const LogSaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataService = DataService();

    final salesState = useState<List<Sale>>([]);
    final productState = useState<List<Product>>([]);

    final selectedProduct = useState<Product?>(null);

    final priceController = useTextEditingController();

    useEffect(() {
      Future<void> loadData() async {
        final result = await dataService.loadSales();
        final resultTwo = await dataService.loadProducts();
        salesState.value = result;
        productState.value = resultTwo;
      }

      loadData();
      return null;
    }, []);

    return Scaffold(
      appBar: AppBar(title: Text('Log Sale')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),

              DropdownButtonFormField(
                value: selectedProduct.value,
                items: productState.value.map((product) {
                  return DropdownMenuItem<Product>(
                    value: product,
                    child: Text(product.name),
                  );
                }).toList(),
                hint: Text('Please select a product'),
                onChanged: (Product? newValue) {
                  selectedProduct.value = newValue;
                  if (newValue != null) {
                    priceController.text = newValue.price.toString();
                  }
                },
              ),

              const SizedBox(height: 16),
              TextField(
                controller: priceController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Price',
                  labelStyle: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                  ),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              FilledButton(
                onPressed: (selectedProduct.value != null)
                    ? () {
                        final name = selectedProduct.value!.name;
                        final price = selectedProduct.value!.price;

                        final sale = Sale(
                          productName: name,
                          price: price,
                          date: DateTime.now(),
                        );
                        final newList = [...salesState.value, sale];

                        salesState.value = newList;
                        dataService.saveSales(newList);

                        context.pop();
                      }
                    : null,
                style: FilledButton.styleFrom(backgroundColor: Colors.blue),
                child: const Text(
                  'Log Sale',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
