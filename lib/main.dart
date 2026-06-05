import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const CalculadoraPlantasApp());
}

class CalculadoraPlantasApp extends StatelessWidget {
  const CalculadoraPlantasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sustrato y Riego',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.light,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.green.shade50, // Limpiado el warning de opacidad
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.green.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.green.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2),
          ),
          labelStyle: TextStyle(color: Colors.green.shade800),
          prefixIconColor: const Color(0xFF2E7D32),
        ),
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
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _diametroController = TextEditingController();
  final TextEditingController _alturaController = TextEditingController();
  
  String _plantaSeleccionada = 'Filodendro';
  final List<String> _tiposPlantas = ['Filodendro', 'Caladio', 'Singonio', 'Romero'];

  double _litrosTotales = 0;
  double _litrosHumus = 0;
  double _litrosCoco = 0;
  double _litrosPerlita = 0;
  String _frecuenciaRiego = '';
  String _consejoCuidado = '';
  bool _calculoRealizado = false;

  void _calcularSustrato() {
    if (_formKey.currentState!.validate()) {
      double diametro = double.parse(_diametroController.text);
      double altura = double.parse(_alturaController.text);
      
      double radio = diametro / 2;
      double volumenCm3 = pi * pow(radio, 2) * altura;
      double volumenLitros = volumenCm3 / 1000;

      double porcHumus = 0, porcCoco = 0, porcPerlita = 0;

      switch (_plantaSeleccionada) {
        case 'Filodendro':
        case 'Caladio':
        case 'Singonio':
          porcCoco = 0.40;
          porcPerlita = 0.30;
          porcHumus = 0.30;
          _frecuenciaRiego = 'Cada 5 a 7 días';
          _consejoCuidado = 'Mantener el sustrato ligeramente húmedo, ideal para interiores iluminados.';
          break;
        case 'Romero':
          porcCoco = 0.30;
          porcPerlita = 0.50;
          porcHumus = 0.20;
          _frecuenciaRiego = 'Cada 10 a 14 días';
          _consejoCuidado = 'Dejar secar el sustrato por completo entre riegos. Requiere sol directo.';
          break;
      }

      setState(() {
        _litrosTotales = volumenLitros;
        _litrosCoco = volumenLitros * porcCoco;
        _litrosPerlita = volumenLitros * porcPerlita;
        _litrosHumus = volumenLitros * porcHumus;
        _calculoRealizado = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Aarón Beltré | 24-1033',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        elevation: 4,
        shadowColor: Colors.black45,
        centerTitle: true,
        leading: const Icon(Icons.eco, color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade50, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.local_florist, size: 64, color: Colors.green.shade700),
                const SizedBox(height: 8),
                Text(
                  'Asistente de Cultivo',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.green.shade900),
                  textAlign: TextAlign.center,
                ),
                Text(
                  'Calculadora de Sustrato y Riego Óptimo',
                  style: TextStyle(fontSize: 14, color: Colors.green.shade600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        DropdownButtonFormField<String>(
                          value: _plantaSeleccionada,
                          decoration: const InputDecoration(
                            labelText: 'Selecciona la Planta',
                            prefixIcon: Icon(Icons.grass),
                          ),
                          items: _tiposPlantas.map((String planta) {
                            return DropdownMenuItem(value: planta, child: Text(planta));
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              _plantaSeleccionada = newValue!;
                            });
                          },
                        ),
                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _diametroController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Diámetro de la maceta (cm)',
                            prefixIcon: Icon(Icons.straighten),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Campo requerido';
                            if (double.tryParse(value) == null) return 'Ingresa un número';
                            if (double.parse(value) <= 0) return 'Debe ser mayor a 0';
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _alturaController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Altura de la maceta (cm)',
                            prefixIcon: Icon(Icons.height),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Campo requerido';
                            if (double.tryParse(value) == null) return 'Ingresa un número';
                            if (double.parse(value) <= 0) return 'Debe ser mayor a 0';
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: _calcularSustrato,
                  icon: const Icon(Icons.analytics, color: Colors.white),
                  label: const Text('Calcular Mezcla Optimizada', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 24),

                if (_calculoRealizado) ...[
                  Card(
                    elevation: 4,
                    shadowColor: Colors.green.shade100,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: BorderSide(color: Colors.green.shade200, width: 1),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.green.shade700,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.assignment_turned_in, color: Colors.white),
                              SizedBox(width: 12),
                              Text(
                                'Diagnóstico de Preparación',
                                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Volumen Total Necesario:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                                  Text('${_litrosTotales.toStringAsFixed(2)} Litros', 
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green.shade900)),
                                ],
                              ),
                              const Divider(height: 24),
                              
                              const Text('Distribución de Componentes:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 12),

                              _buildComponentRow(Icons.layers, 'Fibra de Coco', _litrosCoco, Colors.amber.shade800),
                              const SizedBox(height: 10),
                              _buildComponentRow(Icons.grain, 'Perlita (Drenaje)', _litrosPerlita, Colors.blueGrey),
                              const SizedBox(height: 10),
                              _buildComponentRow(Icons.compost, 'Humus de Lombriz', _litrosHumus, Colors.brown),
                              
                              const Divider(height: 32),
                              
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.blue.shade100),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.water_drop, color: Colors.blue.shade700),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Frecuencia de Riego: $_frecuenciaRiego', 
                                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade900)),
                                          const SizedBox(height: 2),
                                          Text(_consejoCuidado, style: TextStyle(fontSize: 12, color: Colors.blue.shade800)),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Esta es la función que se había quedado por fuera. Ahora está en su lugar correcto.
  Widget _buildComponentRow(IconData icon, String name, double value, Color iconColor) {
    return Row(
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 10),
        Text(name, style: const TextStyle(fontSize: 14)),
        const Spacer(),
        Text('${value.toStringAsFixed(2)} L', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}