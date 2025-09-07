import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:sellar/models/product.dart';
import 'package:sellar/services/data_service.dart';

class ReportScreen extends HookWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dataService = DataService();

    // State variables to hold the final, calculated data
    final thisWeekTotal = useState(0.0);
    final lastWeekTotal = useState(0.0);
    final percentageChange = useState<Object>('N/A');
    final productState = useState<List<Product>>([]);

    // This effect runs only once to load and process all data
    useEffect(() {
      void processAllData() async {
        // 1. Load all sales from storage
        final allSales = await dataService.loadSales();
        final products = await dataService.loadProducts();
        productState.value = products;

        // 2. Calculate date ranges
        final now = DateTime.now();
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        final startOfLastWeek = startOfWeek.subtract(const Duration(days: 7));

        // 3. Filter sales into this week's and last week's lists
        final thisWeekSales = allSales
            .where((sale) => !sale.date.isBefore(startOfWeek))
            .toList();
        final lastWeekSales = allSales
            .where(
              (sale) =>
                  sale.date.isAfter(startOfLastWeek) &&
                  sale.date.isBefore(startOfWeek),
            )
            .toList();

        // 4. Calculate the total sum for each list
        final thisWeekSum = thisWeekSales.fold<double>(
          0.0,
          (sum, sale) => sum + sale.price,
        );
        final lastWeekSum = lastWeekSales.fold<double>(
          0.0,
          (sum, sale) => sum + sale.price,
        );

        // 5. Update the state for the totals
        thisWeekTotal.value = thisWeekSum;
        lastWeekTotal.value = lastWeekSum;

        // 6. Calculate percentage change and update its state
        if (lastWeekSum == 0.0) {
          percentageChange.value = 'N/A';
        } else {
          final double change =
              ((thisWeekSum - lastWeekSum) / lastWeekSum) * 100;
          percentageChange.value = change;
        }
      }

      processAllData();
      return null; // No cleanup needed
    }, []); // The empty list ensures this runs only once

    // The UI part of the widget
    return Scaffold(
      appBar: AppBar(title: const Text('Sales Report')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: productState.value.isEmpty
            ? Center(
                child: InkWell(
                  child: Text('No Products yet. Add one!'),
                  onTap: () => context.go('/'),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This Week',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),

                  Text(
                    '\$${thisWeekTotal.value.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Last Week',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),

                  Text(
                    '\$${lastWeekTotal.value.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Builder to display the percentage change based on its type
                  if (percentageChange.value is double)
                    Builder(
                      builder: (context) {
                        final change = percentageChange.value as double;
                        return Text(
                          '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: change >= 0 ? Colors.green : Colors.red,
                              ),
                        );
                      },
                    )
                  else
                    Text(
                      percentageChange.value.toString(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                ],
              ),
      ),
    );
  }
}
