import 'package:flutter/material.dart';
import '../models/notaModel.dart';

class MenuPrincipalScreen extends StatefulWidget {
  const MenuPrincipalScreen({super.key});

  @override
  _MenuPrincipalScreenState createState() => _MenuPrincipalScreenState();
}

class _MenuPrincipalScreenState extends State<MenuPrincipalScreen> {
  // Datos de ejemplo (luego los reemplazaremos con la base de datos)
  List<Nota> notas = [
    Nota(
      id: '1',
      titulo: 'Bienvenida a Notas Elegantes',
      contenido: 'Esta es tu primera nota. ¡Comienza a escribir tus ideas!',
      fechaCreacion: DateTime.now(),
      fechaActualizacion: DateTime.now(),
      esFavorita: true,
    ),
    Nota(
      id: '2',
      titulo: 'Lista de compras',
      contenido: 'Leche, pan, frutas, vegetales...',
      fechaCreacion: DateTime.now().subtract(Duration(days: 1)),
      fechaActualizacion: DateTime.now().subtract(Duration(days: 1)),
      esFavorita: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notas Elegantes'),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Color(0xFF26C6DA)),
            onPressed: () {
              // Navegar a búsqueda (próxima etapa)
            },
          ),
          IconButton(
            icon: Icon(Icons.category, color: Color(0xFF26C6DA)),
            onPressed: () {
              // Navegar a categorías (próxima etapa)
            },
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _mostrarDialogoNuevaNota();
        },
        tooltip: 'Nueva nota',
        child: Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildBody() {
    if (notas.isEmpty) {
      return _buildEstadoVacio();
    }
    
    return Column(
      children: [
        _buildResumenRapido(),
        Expanded(
          child: _buildListaNotas(),
        ),
      ],
    );
  }

  Widget _buildEstadoVacio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.note_add,
            size: 80,
            color: Color(0xFF7E57C2).withOpacity(0.7),
          ),
          SizedBox(height: 20),
          Text(
            'No hay notas aún',
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFFE0E0E0),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Toca el botón + para crear tu primera nota',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF9E9E9E),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildResumenRapido() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF7E57C2).withOpacity(0.8),
            Color(0xFF2196F3).withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildItemResumen('Total', notas.length, Icons.note),
          _buildItemResumen('Favoritas', 
            notas.where((n) => n.esFavorita).length, 
            Icons.favorite
          ),
          _buildItemResumen('Hoy', 
            notas.where((n) => n.fechaCreacion.day == DateTime.now().day).length, 
            Icons.today
          ),
        ],
      ),
    );
  }

  Widget _buildItemResumen(String titulo, int cantidad, IconData icono) {
    return Column(
      children: [
        Icon(icono, color: Colors.white, size: 24),
        SizedBox(height: 4),
        Text(
          cantidad.toString(),
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          titulo,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildListaNotas() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: notas.length,
      itemBuilder: (context, index) {
        final nota = notas[index];
        return _buildTarjetaNota(nota);
      },
    );
  }

  Widget _buildTarjetaNota(Nota nota) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Color(0xFF2196F3).withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            nota.esFavorita ? Icons.favorite : Icons.note,
            color: nota.esFavorita ? Color(0xFF26C6DA) : Color(0xFF7E57C2),
          ),
        ),
        title: Text(
          nota.titulo,
          style: TextStyle(
            color: Color(0xFFE0E0E0),
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              nota.contenido,
              style: TextStyle(
                color: Color(0xFF9E9E9E),
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 8),
            Text(
              _formatearFecha(nota.fechaActualizacion),
              style: TextStyle(
                color: Color(0xFF26C6DA),
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Color(0xFF7E57C2),
        ),
        onTap: () {
          // Navegar a editar nota (próxima etapa)
          _mostrarMensajeProximamente('Editar nota');
        },
        onLongPress: () {
          _mostrarOpcionesNota(nota);
        },
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha);

    if (diferencia.inDays == 0) {
      return 'Hoy';
    } else if (diferencia.inDays == 1) {
      return 'Ayer';
    } else if (diferencia.inDays < 7) {
      return 'Hace ${diferencia.inDays} días';
    } else {
      return '${fecha.day}/${fecha.month}/${fecha.year}';
    }
  }

  void _mostrarOpcionesNota(Nota nota) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.favorite, color: Color(0xFF26C6DA)),
                title: Text(
                  nota.esFavorita ? 'Quitar de favoritos' : 'Marcar como favorita',
                  style: TextStyle(color: Color(0xFFE0E0E0)),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _toggleFavorito(nota);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text(
                  'Eliminar nota',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _mostrarDialogoEliminar(nota);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _toggleFavorito(Nota nota) {
    setState(() {
      final index = notas.indexWhere((n) => n.id == nota.id);
      if (index != -1) {
        notas[index].esFavorita = !notas[index].esFavorita;
      }
    });
  }

  void _mostrarDialogoNuevaNota() {
    _mostrarMensajeProximamente('Crear nueva nota');
  }

  void _mostrarDialogoEliminar(Nota nota) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF1E1E1E),
        title: Text(
          'Eliminar nota',
          style: TextStyle(color: Color(0xFFE0E0E0)),
        ),
        content: Text(
          '¿Estás seguro de que quieres eliminar "${nota.titulo}"?',
          style: TextStyle(color: Color(0xFF9E9E9E)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar', style: TextStyle(color: Color(0xFF26C6DA))),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                notas.removeWhere((n) => n.id == nota.id);
              });
              Navigator.pop(context);
            },
            child: Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _mostrarMensajeProximamente(String caracteristica) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$caracteristica - Próximamente en la siguiente etapa!'),
        backgroundColor: Color(0xFF7E57C2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}