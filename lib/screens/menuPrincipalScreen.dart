import 'package:flutter/material.dart';
import '../models/notaModel.dart';
import '../services/databaseService.dart';
import 'notaNuevaScreen.dart';

class MenuPrincipalScreen extends StatefulWidget {
  const MenuPrincipalScreen({super.key});

  @override
  _MenuPrincipalScreenState createState() => _MenuPrincipalScreenState();
}

class _MenuPrincipalScreenState extends State<MenuPrincipalScreen> {
  List<Nota> notas = [];
  final DatabaseService _databaseService = DatabaseService();
  bool _isLoading = true;
  String _filtroActual = 'Todas';
  final List<String> _filtros = ['Todas', 'Favoritas', 'Recientes'];

  @override
  void initState() {
    super.initState();
    _cargarNotas();
  }

  Future<void> _cargarNotas() async {
  setState(() {
    _isLoading = true;
  });
  
  try {
    List<Nota> notasCargadas;
    
    switch (_filtroActual) {
      case 'Favoritas':
        notasCargadas = await _databaseService.getNotasFavoritas();
        break;
      case 'Recientes':
        notasCargadas = await _databaseService.getNotas();
        // Filtrar solo las de los últimos 7 días
        final hace7Dias = DateTime.now().subtract(Duration(days: 7));
        notasCargadas = notasCargadas.where((nota) => 
          nota.fechaCreacion.isAfter(hace7Dias)
        ).toList();
        break;
      default:
        notasCargadas = await _databaseService.getNotas();
    }
    
    setState(() {
      notas = notasCargadas;
      _isLoading = false;
    });
    
    print('🔄 Notas cargadas: ${notas.length}');
    
  } catch (e) {
    print('❌ Error cargando notas: $e');
    setState(() {
      _isLoading = false;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error al cargar las notas: $e'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
      ),
    );
  }
}

  void _aplicarFiltro(String filtro) {
    setState(() {
      _filtroActual = filtro;
    });
    _cargarNotas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Color(0xFF1E1E1E),
        title: Text(
          'NotaXpress',
          style: TextStyle(
            color: Color(0xFFE0E0E0),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Color(0xFF26C6DA)),
            onPressed: _mostrarBusqueda,
            tooltip: 'Buscar notas',
          ),
          IconButton(
            icon: Icon(Icons.category, color: Color(0xFF26C6DA)),
            onPressed: _mostrarCategorias,
            tooltip: 'Ver categorías',
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: Color(0xFF26C6DA)),
            onPressed: _cargarNotas,
            tooltip: 'Actualizar notas',
          ),
        ],
      ),
      body: _isLoading ? _buildCargando() : _buildBody(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFF7E57C2),
        onPressed: _navegarANuevaNota,
        tooltip: 'Nueva nota',
        child: Icon(Icons.add, size: 28, color: Colors.white),
      ),
    );
  }

  Widget _buildCargando() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFF26C6DA)),
          SizedBox(height: 16),
          Text(
            'Cargando notas...',
            style: TextStyle(
              color: Color(0xFFE0E0E0),
              fontSize: 16,
            ),
          ),
        ],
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
          SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _navegarANuevaNota,
            icon: Icon(Icons.add),
            label: Text('Crear primera nota'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF7E57C2),
              foregroundColor: Colors.white,
            ),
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

    final totalFavoritas = notas.where((n) => n.esFavorita).length;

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
          _buildItemResumen('Favoritas', totalFavoritas, Icons.favorite),
          _buildItemResumen('Hoy', notasHoy, Icons.today),
        ],
      ),
    );
  }

  Widget _buildFiltrosRapidos() {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        children: _filtros.map((filtro) {
          return _buildFiltroChip(filtro, _filtroActual == filtro, () {
            _aplicarFiltro(filtro);
          });
        }).toList(),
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
            border: Border.all(
              color: activo ? Color(0xFF7E57C2) : Color(0xFF404040),
            ),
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
      color: Color(0xFF1E1E1E),
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: nota.esFavorita ? 
              Color(0xFFFFD700).withOpacity(0.2) : 
              Color(0xFF2196F3).withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: nota.esFavorita ? Color(0xFFFFD700) : Color(0xFF2196F3),
              width: 1,
            ),
          ),
          child: Icon(
            nota.esFavorita ? Icons.favorite : Icons.note,
            color: nota.esFavorita ? Color(0xFFFFD700) : Color(0xFF2196F3),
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
                SizedBox(width: 12),
                if (nota.categoriaId.isNotEmpty && nota.categoriaId != 'General')
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Color(0xFF7E57C2).withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      nota.categoriaId,
                      style: TextStyle(
                        color: Color(0xFF7E57C2),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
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
                leading: Icon(
                  Icons.favorite,
                  color: nota.esFavorita ? Colors.red : Color(0xFF26C6DA),
                ),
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
              ListTile(
                leading: Icon(Icons.content_copy, color: Color(0xFF2196F3)),
                title: Text(
                  'Duplicar nota',
                  style: TextStyle(color: Color(0xFFE0E0E0)),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _duplicarNota(nota);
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

  void _toggleFavorito(Nota nota) async {
    final notaActualizada = nota.copyWith(
      esFavorita: !nota.esFavorita,
      fechaActualizacion: DateTime.now(),
    );

    try {
      await _databaseService.updateNota(notaActualizada);
      await _cargarNotas();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            notaActualizada.esFavorita ? 
              'Nota agregada a favoritos' : 
              'Nota removida de favoritos'
          ),
          backgroundColor: Color(0xFF7E57C2),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print('Error actualizando favorito: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al actualizar la nota'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _duplicarNota(Nota nota) async {
    final notaDuplicada = nota.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: '${nota.titulo} (Copia)',
      fechaCreacion: DateTime.now(),
      fechaActualizacion: DateTime.now(),
    );

    try {
      await _databaseService.insertNota(notaDuplicada);
      await _cargarNotas();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Nota duplicada exitosamente'),
          backgroundColor: Color(0xFF7E57C2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      print('Error duplicando nota: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al duplicar la nota'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _navegarANuevaNota() {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => NotaNuevaScreen()),
  ).then((nuevaNota) {
    if (nuevaNota != null && nuevaNota is Nota) {
      _guardarNotaEnDB(nuevaNota);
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
      _actualizarNotaEnDB(notaEditada);
    }
  });
}

Future<void> _guardarNotaEnDB(Nota nota) async {
  try {
    await _databaseService.insertNota(nota);
    await _cargarNotas(); // Recargar la lista después de guardar
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nota creada exitosamente'),
        backgroundColor: Color(0xFF7E57C2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  } catch (e) {
    print('Error guardando nota: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error al guardar la nota'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

Future<void> _actualizarNotaEnDB(Nota nota) async {
  try {
    await _databaseService.updateNota(nota);
    await _cargarNotas(); // Recargar la lista después de actualizar
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Nota actualizada'),
        backgroundColor: Color(0xFF7E57C2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  } catch (e) {
    print('Error actualizando nota: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error al actualizar la nota'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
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
            onPressed: () async {
              try {
                await _databaseService.deleteNota(nota.id);
                await _cargarNotas();
                Navigator.pop(context);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Nota eliminada'),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } catch (e) {
                print('Error eliminando nota: $e');
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error al eliminar la nota'),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _mostrarBusqueda() {
    showSearch(
      context: context,
      delegate: _BusquedaNotasDelegate(_databaseService),
    ).then((resultado) {
      if (resultado != null) {
        _navegarAEditarNota(resultado);
      }
    });
  }

  void _mostrarCategorias() async {
    try {
      final categorias = await _databaseService.getCategorias();
      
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
                Text(
                  'Categorías',
                  style: TextStyle(
                    color: Color(0xFFE0E0E0),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 16),
                if (categorias.isEmpty)
                  Text(
                    'No hay categorías creadas',
                    style: TextStyle(color: Color(0xFF9E9E9E)),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: categorias.length,
                      itemBuilder: (context, index) {
                        final categoria = categorias[index];
                        return ListTile(
                          leading: Icon(Icons.category, color: Color(0xFF7E57C2)),
                          title: Text(
                            categoria,
                            style: TextStyle(color: Color(0xFFE0E0E0)),
                          ),
                          trailing: Icon(Icons.chevron_right, color: Color(0xFF7E57C2)),
                          onTap: () {
                            Navigator.pop(context);
                            _filtrarPorCategoria(categoria);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      print('Error cargando categorías: $e');
    }
  }

  void _filtrarPorCategoria(String categoria) {
    // Implementar filtrado por categoría
    _mostrarMensajeProximamente('Filtrado por categoría: $categoria');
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

class _BusquedaNotasDelegate extends SearchDelegate<Nota> {
  final DatabaseService _databaseService;

  _BusquedaNotasDelegate(this._databaseService);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null!);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildResultadosBusqueda();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildResultadosBusqueda();
  }

  Widget _buildResultadosBusqueda() {
    return FutureBuilder<List<Nota>>(
      future: _databaseService.buscarNotas(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error en la búsqueda'));
        }

        final notas = snapshot.data ?? [];

        if (notas.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search, size: 64, color: Color(0xFF9E9E9E)),
                SizedBox(height: 16),
                Text(
                  'No se encontraron notas',
                  style: TextStyle(color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: notas.length,
          itemBuilder: (context, index) {
            final nota = notas[index];
            return ListTile(
              leading: Icon(
                nota.esFavorita ? Icons.favorite : Icons.note,
                color: nota.esFavorita ? Colors.red : Color(0xFF7E57C2),
              ),
              title: Text(nota.titulo),
              subtitle: Text(
                nota.contenido,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () {
                close(context, nota);
              },
            );
          },
        );
      },
    );
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return theme.copyWith(
      scaffoldBackgroundColor: Color(0xFF121212),
      appBarTheme: AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        iconTheme: IconThemeData(color: Color(0xFFE0E0E0)),
      ),
      textTheme: theme.textTheme.copyWith(
        titleLarge: TextStyle(
          color: Color(0xFFE0E0E0),
          fontSize: 18,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: Color(0xFF9E9E9E)),
        border: InputBorder.none,
      ),
    );
  }
}