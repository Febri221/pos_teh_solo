import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/product_repository.dart';
import '../../../../core/database/app_database.dart';
import 'product_state.dart';
import 'product_event.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository repository;

  ProductBloc(this.repository) : super(ProductInitial()) {
    on<LoadProducts>((event, emit) async {
      emit(ProductLoading());

      await emit.forEach<List<ProductEntityData>>(
        repository.watchProducts(),
        onData: (products) => ProductLoaded(products),
        onError: (error, stackTrace) => ProductError(error.toString()),
      );
    });

    
  }
}
