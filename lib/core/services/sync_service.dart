import 'package:drift/drift.dart'; // Wajib import untuk pakai Value()
import 'package:supabase_flutter/supabase_flutter.dart';
import '../database/app_database.dart';

class SyncService {
  final AppDatabase database;
  final SupabaseClient _supabase = Supabase.instance.client;

  SyncService(this.database);

  // 1. PUSH: Kirim data lokal ke Supabase
  Future<void> syncLocalToServer() async {
    try {
      final localOrders = await database.select(database.orders).get();
      for (var order in localOrders) {
        await _supabase.from('orders').upsert({
          'id': order.id,
          'invoice_number': order.invoiceNumber,
          'created_at': order.createdAt.toIso8601String(),
          'total_amount': order.totalAmount,
          'payment_method': order.paymentMethod,
          'amount_tendered': order.amountTendered,
          'cashier_name': order.cashierName,
        });

        final localItems = await (database.select(database.orderItems)
              ..where((tbl) => tbl.orderId.equals(order.id)))
            .get();

        for (var item in localItems) {
          await _supabase.from('order_items').upsert({
            'id': item.id,
            'order_id': item.orderId,
            'product_id': item.productId,
            'product_name': item.productName,
            'size': item.size,
            'unit_price': item.unitPrice,
            'quantity': item.quantity,
            'subtotal': item.subtotal,
          });
        }
      }
      print('PUSH SYNC BERHASIL 🚀');
    } catch (e) {
      print('PUSH GAGAL: $e');
      rethrow;
    }
  }

  // 2. PULL: Tarik data dari Supabase ke lokal (Drift)
  Future<void> syncServerToLocal() async {
    try {
      // Tarik tabel orders dari cloud
      final remoteOrders = await _supabase.from('orders').select();
      for (var o in remoteOrders) {
        await database.into(database.orders).insertOnConflictUpdate(
              OrdersCompanion(
                id: Value(o['id']),
                invoiceNumber: Value(o['invoice_number']),
                createdAt: Value(DateTime.parse(o['created_at'])),
                totalAmount: Value((o['total_amount'] as num).toDouble()),
                paymentMethod: Value(o['payment_method']),
                amountTendered: Value((o['amount_tendered'] as num).toDouble()),
                cashierName: Value(o['cashier_name']),
              ),
            );
      }

      // Tarik tabel order_items dari cloud
      final remoteItems = await _supabase.from('order_items').select();
      for (var i in remoteItems) {
        await database.into(database.orderItems).insertOnConflictUpdate(
              OrderItemsCompanion(
                id: Value(i['id']),
                orderId: Value(i['order_id']),
                productId: Value(i['product_id']),
                productName: Value(i['product_name']),
                size: Value(i['size']),
                unitPrice: Value((i['unit_price'] as num).toDouble()),
                quantity: Value(i['quantity']),
                subtotal: Value((i['subtotal'] as num).toDouble()),
              ),
            );
      }
      print('PULL SYNC BERHASIL ☁️⬇️');
    } catch (e) {
      print('PULL GAGAL: $e');
      rethrow;
    }
  }

  // 3. FULL SYNC: Jalankan Push lalu Pull sekaligus
  Future<void> fullSync() async {
    await syncLocalToServer();
    await syncServerToLocal();
  }
}