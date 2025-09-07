import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:sellar/models/product.dart';
import 'package:sellar/services/data_service.dart';

class HomeScreen extends HookWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataService = DataService();
    final productsState = useState<List<Product>>([]);

    final productNameController = useTextEditingController();
    final productPriceController = useTextEditingController();

    void clearControllers() {
      productPriceController.clear();
      productNameController.clear();
    }

    useEffect(() {
      Future<void> loadProducts() async {
        final result = await dataService.loadProducts();
        productsState.value = result;
      }

      loadProducts();
      return null;
    }, []);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            onPressed: () => context.push('/log-sale'),
            icon: Icon(Icons.point_of_sale),
          ),

          IconButton(
            onPressed: () => context.push('/report'),
            icon: Icon(Icons.analytics),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Add New Product'),
              content: Column(
                // Wrap with a Column
                mainAxisSize: MainAxisSize.min, // Use min size for the column
                children: [
                  TextField(
                    controller: productNameController, // Call the hook creator
                    decoration: InputDecoration(
                      labelText: 'Product Name',
                      labelStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                      ),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: productPriceController,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*$')),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Product Price',
                      labelStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                      ),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    clearControllers();
                    context.pop();
                  },
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                ),

                FilledButton(
                  onPressed: () {
                    if (productPriceController.text.trim().isEmpty ||
                        productNameController.text.trim().isEmpty) {
                      return;
                    }

                    final name = productNameController.text;
                    final price = double.parse(productPriceController.text);

                    final newProduct = Product(name: name, price: price);

                    final newList = [...productsState.value, newProduct];
                    productsState.value = newList;

                    dataService.saveProducts(newList);

                    clearControllers();

                    context.pop();
                  },
                  style: FilledButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text(
                    'Add Product',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          );
        },
        child: Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: productsState.value.length,
        itemBuilder: (BuildContext context, int index) {
          return ListTile(
            leading: Container(
              decoration: BoxDecoration(
                color: Colors.indigo,
                shape: BoxShape.circle,
              ),
              padding: EdgeInsets.all(8),
              child: Icon(
                Icons.inventory_2_outlined,
                color: Colors.white,
                size: 24,
              ),
            ),
            title: Text(
              productsState.value[index].name,
              style: TextStyle(fontSize: 18),
            ),
            subtitle: Text(
              productsState.value[index].price.toString(),
              style: TextStyle(fontSize: 14),
            ),
          );
        },
      ),
    );
  }
}
