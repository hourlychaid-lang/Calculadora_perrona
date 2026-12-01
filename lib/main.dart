import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MiCalculadoraApp());
}

class MiCalculadoraApp extends StatelessWidget {
  const MiCalculadoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Quita la cinta de "debug"
      title: 'Mi Calculadora',
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        useMaterial3: true,
      ),
      home: const PantallaCalculadora(),
    );
  }
}

class PantallaCalculadora extends StatefulWidget {
  const PantallaCalculadora({super.key});

  @override
  State<PantallaCalculadora> createState() => _PantallaCalculadoraState();
}

class _PantallaCalculadoraState extends State<PantallaCalculadora> {
  String _expresion = ''; 
  String _resultado = '0';
  bool _nuevaOperacion = false; // ESTA ES LA CLAVE PARA TU PROBLEMA

  void _presionarBoton(String valor) {
    setState(() {
      if (valor == 'C') {
        // Limpiar todo
        _expresion = '';
        _resultado = '0';
        _nuevaOperacion = false;
      } else if (valor == '⌫') {
        // Borrar el último caracter
        if (_expresion.isNotEmpty) {
          _expresion = _expresion.substring(0, _expresion.length - 1);
          _resultado = _expresion.isEmpty ? '0' : _expresion;
        }
      } else if (valor == '=') {
        // Calcular el resultado
        try {
          String expresionFinal = _expresion.replaceAll('×', '*').replaceAll('÷', '/');
          Parser p = Parser();
          Expression exp = p.parse(expresionFinal);
          ContextModel cm = ContextModel();
          double eval = exp.evaluate(EvaluationType.REAL, cm);
          
          // Quitar el ".0" si el resultado es entero
          _resultado = eval.toString();
          if (_resultado.endsWith('.0')) {
            _resultado = _resultado.substring(0, _resultado.length - 2);
          }
          
          _nuevaOperacion = true; // Activamos la bandera
        } catch (e) {
          _resultado = 'Error';
          _nuevaOperacion = true;
        }
      } else {
        // Si acabamos de calcular y presionan un número u operador
        if (_nuevaOperacion) {
          if (['+', '-', '×', '÷'].contains(valor)) {
            // Si es un operador, seguimos usando el resultado anterior (ej: 5 + 3 = 8, luego + 2 = 10)
            _expresion = _resultado;
          } else {
            // Si es un número, empezamos de cero
            _expresion = '';
          }
          _nuevaOperacion = false; // Desactivamos la bandera
        }
        
        _expresion += valor;
        _resultado = _expresion;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final botones = [
      'C', '⌫', '(', ')',
      '7', '8', '9', '÷',
      '4', '5', '6', '×',
      '1', '2', '3', '-',
      '0', '.', '=', '+',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Calculadora Flutter')),
      body: Column(
        children: [
          // Pantalla donde se muestra la expresión y el resultado
          Expanded(
            flex: 2,
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _expresion,
                    style: const TextStyle(fontSize: 24, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _resultado,
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Zona de botones
          Expanded(
            flex: 5,
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              // childAspectRatio ajusta la forma de los botones para que no se vean gigantes
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.2, // <-- Hace los botones más rectangulares y menos cuadrados
              ),
              itemCount: botones.length,
              itemBuilder: (context, index) {
                final texto = botones[index];
                
                return ElevatedButton(
                  onPressed: () => _presionarBoton(texto),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _colorBoton(texto),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    texto,
                    style: const TextStyle(fontSize: 26),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _colorBoton(String texto) {
    if (texto == '=') return Colors.green;
    if (['÷', '×', '-', '+'].contains(texto)) return Colors.orange;
    if (texto == 'C') return Colors.redAccent;
    if (texto == '⌫') return Colors.blueAccent;
    return Colors.blueGrey;
  }
}