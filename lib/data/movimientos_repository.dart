import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/gasto.dart';
import '../models/ingreso.dart';

class MovimientosRepository {
  Future<List<Gasto>> cargarGastos() async {
    final preferencias = await SharedPreferences.getInstance();
    final datos = preferencias.getString('gastos') ?? '[]';
    return (jsonDecode(datos) as List<dynamic>)
        .map((gasto) => Gasto.fromJson(gasto as Map<String, dynamic>))
        .toList();
  }

  Future<void> guardarGastos(List<Gasto> gastos) async {
    final preferencias = await SharedPreferences.getInstance();
    final guardado = await preferencias.setString(
      'gastos',
      jsonEncode(gastos.map((gasto) => gasto.toJson()).toList()),
    );
    if (!guardado) {
      throw StateError('No se pudo guardar el gasto en el dispositivo.');
    }
  }

  Future<void> eliminarGastos(List<Gasto> gastos) async {
    final preferencias = await SharedPreferences.getInstance();
    final guardado = await preferencias.setString(
      'gastos',
      jsonEncode(gastos.map((gasto) => gasto.toJson()).toList()),
    );
    if (!guardado) {
      throw StateError('No se pudieron eliminar los gastos.');
    }
  }

  Future<List<Ingreso>> cargarIngresos() async {
    final preferencias = await SharedPreferences.getInstance();
    final datos = preferencias.getString('ingresos') ?? '[]';
    return (jsonDecode(datos) as List<dynamic>)
        .map((ingreso) => Ingreso.fromJson(ingreso as Map<String, dynamic>))
        .toList();
  }

  Future<void> guardarIngresos(List<Ingreso> ingresos) async {
    final preferencias = await SharedPreferences.getInstance();
    final guardado = await preferencias.setString(
      'ingresos',
      jsonEncode(ingresos.map((ingreso) => ingreso.toJson()).toList()),
    );
    if (!guardado) {
      throw StateError('No se pudo guardar el ingreso en el dispositivo.');
    }
  }

  Future<void> eliminarIngresos(List<Ingreso> ingresos) async {
    final preferencias = await SharedPreferences.getInstance();
    final guardado = await preferencias.setString(
      'ingresos',
      jsonEncode(ingresos.map((ingreso) => ingreso.toJson()).toList()),
    );
    if (!guardado) {
      throw StateError('No se pudieron eliminar los ingresos.');
    }
  }
}
