import 'package:flutter/material.dart';
import '../models/notaModel.dart';
import 'notaNuevaScreen.dart';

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
      titulo: 'Bienvenida a NotaXpress',
      contenido: 'Esta es tu primera nota. ¡Comienza a escribir tus ideas!',
      fechaCreacion: DateTime.now(),
      fechaActualizacion: DateTime.now(),
      esFavorita: true,
    ),
    Nota(
      id: '2',
      titulo: 'Lista de compras',
      contenido: 'Leche, pan, frutas, vegetales, huevos, yogurt...',
      fechaCreacion: DateTime.now().subtract(Duration(days: 1)),
      fechaActualizacion: DateTime.now().subtract(Duration(days: 1)),
      esFavorita: false,
    ),
    Nota(
      id: '3',
      titulo: 'Ideas para el proyecto',
      contenido: 'Investigar sobre Flutter, Diseñar la UI, Implementar base de datos...',
      fechaCreacion: DateTime.now().subtract(Duration(days: 2)),
      fechaActualizacion: DateTime.now(),
      esFavorita: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('NotaXpress'),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Color(0xFF26C6DA)),
            onPressed: () {
              _mostrarMensajeProximamente('Búsqueda de notas');
            },
          ),
          IconButton(
            icon: Icon(Icons.category, color: Color(0xFF26C6DA)),
            onPressed: () {
              _mostrarMensajeProximamente('Gestión de categorías');
            },
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: _navegarANuevaNota,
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
        SizedBox(height: 8),
        _buildFiltrosRapidos(),
        SizedBox(height: 8),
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
    final notasHoy = notas.where((n) => 
      n.fechaCreacion.day == DateTime.now().day &&
      n.fechaCreacion.month == DateTime.now().month &&
      n.fechaCreacion.year == DateTime.now().year
    ).length;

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
          _buildItemResumen('Hoy', notasHoy, Icons.today),
        ],
      ),
    );
  }

  Widget _buildFiltrosRapidos() {
    return Container(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildFiltroChip('Todas', true, () {}),
          _buildFiltroChip('Favoritas', false, () {
            _mostrarMensajeProximamente('Filtrar favoritas');
          }),
          _buildFiltroChip('Recientes', false, () {
            _mostrarMensajeProximamente('Filtrar recientes');
          }),
        ],
      ),
    );
  }

  Widget _buildFiltroChip(String texto, bool activo, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: activo ? Color(0xFF7E57C2) : Color(0xFF2D2D2D),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            texto,
            style: TextStyle(
              color: Colors.white,
              fontWeight: activo ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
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
            Row(
              children: [
                Icon(Icons.access_time, size: 12, color: Color(0xFF26C6DA)),
                SizedBox(width: 4),
                Text(
                  _formatearFecha(nota.fechaActualizacion),
                  style: TextStyle(
                    color: Color(0xFF26C6DA),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Color(0xFF7E57C2),
        ),
        onTap: () {
          _navegarAEditarNota(nota);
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
      return 'Hoy a las ${_formatearHora(fecha)}';
    } else if (diferencia.inDays == 1) {
      return 'Ayer a las ${_formatearHora(fecha)}';
    } else if (diferencia.inDays < 7) {
      return 'Hace ${diferencia.inDays} días';
    } else {
      return '${fecha.day}/${fecha.month}/${fecha.year}';
    }
  }

  String _formatearHora(DateTime fecha) {
    return '${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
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
                leading: Icon(Icons.edit, color: Color(0xFF7E57C2)),
                title: Text(
                  'Editar nota',
                  style: TextStyle(color: Color(0xFFE0E0E0)),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _navegarAEditarNota(nota);
                },
              ),
              Divider(color: Color(0xFF2D2D2D)),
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
        
        // Mostrar mensaje de confirmación
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              notas[index].esFavorita ? 
                'Nota agregada a favoritos' : 
                'Nota removida de favoritos'
            ),
            backgroundColor: Color(0xFF7E57C2),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    });
  }

  void _navegarANuevaNota() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => NotaNuevaScreen()),
    ).then((nuevaNota) {
      if (nuevaNota != null && nuevaNota is Nota) {
        setState(() {
          // Verificar si la nota ya existe (para evitar duplicados)
          final notaExistente = notas.indexWhere((n) => n.id == nuevaNota.id);
          if (notaExistente == -1) {
            notas.insert(0, nuevaNota); // Agregar al inicio
          }
        });
        
        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Nota creada exitosamente'),
            backgroundColor: Color(0xFF7E57C2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  void _navegarAEditarNota(Nota nota) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotaNuevaScreen(notaEditar: nota),
      ),
    ).then((notaEditada) {
      if (notaEditada != null && notaEditada is Nota) {
        setState(() {
          final index = notas.indexWhere((n) => n.id == notaEditada.id);
          if (index != -1) {
            notas[index] = notaEditada;
          }
        });
        
        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Nota actualizada'),
            backgroundColor: Color(0xFF7E57C2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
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
              
              // Mostrar mensaje de eliminación
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Nota eliminada'),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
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
        content: Text('$caracteristica - Próximamente!'),
        backgroundColor: Color(0xFF2196F3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}