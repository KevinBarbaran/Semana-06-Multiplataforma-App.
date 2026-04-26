import 'package:flutter/material.dart';
import 'dart:ui';

void main() => runApp(const MaterialApp(
      home: AgendaPremium2026(),
      debugShowCheckedModeBanner: false,
    ));

class AgendaPremium2026 extends StatefulWidget {
  const AgendaPremium2026({super.key});

  @override
  State<AgendaPremium2026> createState() => _AgendaPremium2026State();
}

class _AgendaPremium2026State extends State<AgendaPremium2026> with SingleTickerProviderStateMixin {
  // Estructura de datos: Día -> { Hora: Tarea }
  Map<int, Map<int, String>> agendaMaestra = {
    16: {9: "Reunión de Software", 14: "Gimnasio", 20: "Cena Familiar"},
    25: {11: "Entrega Final Flutter", 15: "Asesoría"},
  };

  int? diaSeleccionado;
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08080A),
      body: Stack(
        children: [
          _buildAnimatedBackground(),
          Row(
            children: [
              // PANEL IZQUIERDO: Calendario Mensual
              Expanded(
                flex: 2,
                child: _buildVistaMensual(),
              ),
              // PANEL DERECHO: Detalle 24 Horas
              Expanded(
                flex: 1,
                child: _buildVistaDiaria(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(_bgController.value * 2 - 1, _bgController.value * -1),
              radius: 1.5,
              colors: const [Color(0xFF1A1A2E), Color(0xFF08080A)],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVistaMensual() {
    return Container(
      margin: const EdgeInsets.all(30),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("ABRIL 2026", style: TextStyle(color: Colors.amber, fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const Text("Selecciona un día para gestionar tus horas", style: TextStyle(color: Colors.white38)),
          const SizedBox(height: 30),
          _buildDiasSemanaHeader(),
          const Divider(color: Colors.white10, height: 40),
          Expanded(child: _buildGridMensual()),
        ],
      ),
    );
  }

  Widget _buildDiasSemanaHeader() {
    final dias = ["LUN", "MAR", "MIE", "JUE", "VIE", "SAB", "DOM"];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: dias.map((d) => Expanded(child: Center(child: Text(d, style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold))))).toList(),
    );
  }

  Widget _buildGridMensual() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, crossAxisSpacing: 15, mainAxisSpacing: 15),
      itemCount: 32, // Abril 2026 empieza Miércoles (2 espacios iniciales)
      itemBuilder: (context, index) {
        if (index < 2) return const SizedBox();
        int dia = index - 1;
        bool tieneTareas = agendaMaestra.containsKey(dia);
        bool activo = diaSeleccionado == dia;

        return InkWell(
          onTap: () => setState(() => diaSeleccionado = dia),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: activo ? Colors.amber : (tieneTareas ? Colors.amber.withOpacity(0.1) : Colors.white.withOpacity(0.05)),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: activo ? Colors.amber : (tieneTareas ? Colors.amber.withOpacity(0.5) : Colors.white10)),
              boxShadow: activo ? [BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 15)] : [],
            ),
            child: Center(
              child: Text("$dia", style: TextStyle(color: activo ? Colors.black : Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVistaDiaria() {
    if (diaSeleccionado == null) {
      return const Center(child: Text("Selecciona un día\npara ver tu agenda", textAlign: TextAlign.center, style: TextStyle(color: Colors.white24, fontSize: 20)));
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(0, 30, 30, 30),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(25),
            child: Text("Día $diaSeleccionado", style: const TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: 24,
              itemBuilder: (context, hora) {
                String? tarea = agendaMaestra[diaSeleccionado!]?[hora];
                return _buildFilaHora(hora, tarea);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilaHora(int hora, String? tarea) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white10, width: 0.5))),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text("${hora.toString().padLeft(2, '0')}:00", style: const TextStyle(color: Colors.white38, fontSize: 12)),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _agregarTareaDialog(hora),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tarea != null ? Colors.amber.withOpacity(0.2) : Colors.white.withOpacity(0.02),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tarea != null ? Colors.amber.withOpacity(0.5) : Colors.transparent),
                ),
                child: Text(tarea ?? "+ Agregar actividad", style: TextStyle(color: tarea != null ? Colors.white : Colors.white10, fontSize: 14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _agregarTareaDialog(int hora) {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          title: Text("Nueva Agenda: $hora:00", style: const TextStyle(color: Colors.amber)),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(hintText: "¿Qué planeas hacer?", hintStyle: TextStyle(color: Colors.white24)),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar", style: TextStyle(color: Colors.white38))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
              onPressed: () {
                setState(() {
                  if (agendaMaestra[diaSeleccionado!] == null) agendaMaestra[diaSeleccionado!] = {};
                  agendaMaestra[diaSeleccionado!]![hora] = controller.text;
                });
                Navigator.pop(context);
              },
              child: const Text("Agendar", style: TextStyle(color: Colors.black)),
            ),
          ],
        ),
      ),
    );
  }
}