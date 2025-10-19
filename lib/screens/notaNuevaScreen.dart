import 'package:flutter/material.dart';
import '../models/notaModel.dart';

class NotaNuevaScreen extends StatefulWidget {
  final Nota? notaEditar;

  const NotaNuevaScreen({super.key, this.notaEditar});

  @override
  _NotaNuevaScreenState createState() => _NotaNuevaScreenState();
}

class _NotaNuevaScreenState extends State<NotaNuevaScreen> {
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _contenidoController = TextEditingController();
  final TextEditingController _categoriaController = TextEditingController();
  
  bool _esNegrita = false;
  bool _esCursiva = false;
  bool _esSubrayado = false;
  double _tamanoFuente = 16.0;
  Color _colorTexto = Colors.white;
  String _categoriaSeleccionada = 'General';
  List<String> _categorias = ['General', 'Personal', 'Trabajo', 'Estudio'];

  @override
  void initState() {
    super.initState();
    // Si estamos editando una nota, cargamos los datos
    if (widget.notaEditar != null) {
      _tituloController.text = widget.notaEditar!.titulo;
      _contenidoController.text = widget.notaEditar!.contenido;
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _contenidoController.dispose();
    _categoriaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF121212),
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBarraHerramientas(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Color(0xFF1E1E1E),
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: Color(0xFF26C6DA)),
        onPressed: _regresarAlMenu,
      ),
      title: Text(
        widget.notaEditar != null ? 'Editar Nota' : 'Nueva Nota',
        style: TextStyle(
          color: Color(0xFFE0E0E0),
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.save, color: Color(0xFF26C6DA)),
          onPressed: _guardarNota,
          tooltip: 'Guardar nota',
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCampoTitulo(),
          SizedBox(height: 16),
          Expanded(
            child: _buildCampoContenido(),
          ),
        ],
      ),
    );
  }

  Widget _buildCampoTitulo() {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _tituloController,
        style: TextStyle(
          color: Color(0xFFE0E0E0),
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: 'Título de la nota...',
          hintStyle: TextStyle(
            color: Color(0xFF9E9E9E),
            fontSize: 20,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        maxLines: 1,
        textInputAction: TextInputAction.next,
      ),
    );
  }

  Widget _buildCampoContenido() {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _contenidoController,
        style: TextStyle(
          color: _colorTexto,
          fontSize: _tamanoFuente,
          fontWeight: _esNegrita ? FontWeight.bold : FontWeight.normal,
          fontStyle: _esCursiva ? FontStyle.italic : FontStyle.normal,
          decoration: _esSubrayado ? TextDecoration.underline : TextDecoration.none,
        ),
        decoration: InputDecoration(
          hintText: 'Escribe tu nota aquí...',
          hintStyle: TextStyle(
            color: Color(0xFF9E9E9E),
            fontSize: 16,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
      ),
    );
  }

  Widget _buildBarraHerramientas() {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Color(0xFF1E1E1E),
        border: Border(
          top: BorderSide(
            color: Color(0xFF2D2D2D),
            width: 1,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBotonFormato(
            icono: Icons.format_bold,
            activo: _esNegrita,
            onTap: _toggleNegrita,
            tooltip: 'Negrita',
          ),
          _buildBotonFormato(
            icono: Icons.format_italic,
            activo: _esCursiva,
            onTap: _toggleCursiva,
            tooltip: 'Cursiva',
          ),
          _buildBotonFormato(
            icono: Icons.format_underline,
            activo: _esSubrayado,
            onTap: _toggleSubrayado,
            tooltip: 'Subrayado',
          ),
          _buildBotonTamano(),
          _buildBotonColor(),
          _buildBotonCategoria(),
        ],
      ),
    );
  }

  Widget _buildBotonFormato({
    required IconData icono,
    required bool activo,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: activo ? Color(0xFF7E57C2).withOpacity(0.3) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icono,
            color: activo ? Color(0xFF7E57C2) : Color(0xFF9E9E9E),
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildBotonTamano() {
    return PopupMenuButton<double>(
      tooltip: 'Tamaño de texto',
      icon: Icon(
        Icons.text_fields,
        color: Color(0xFF9E9E9E),
      ),
      color: Color(0xFF1E1E1E),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 14.0,
          child: Text('Pequeño', 
            style: TextStyle(color: Colors.white, fontSize: 14)),
        ),
        PopupMenuItem(
          value: 16.0,
          child: Text('Normal', 
            style: TextStyle(color: Colors.white, fontSize: 16)),
        ),
        PopupMenuItem(
          value: 18.0,
          child: Text('Grande', 
            style: TextStyle(color: Colors.white, fontSize: 18)),
        ),
        PopupMenuItem(
          value: 20.0,
          child: Text('Muy grande', 
            style: TextStyle(color: Colors.white, fontSize: 20)),
        ),
      ],
      onSelected: (nuevoTamano) {
        setState(() {
          _tamanoFuente = nuevoTamano;
        });
      },
    );
  }

  Widget _buildBotonColor() {
    return PopupMenuButton<Color>(
      tooltip: 'Color de texto',
      icon: Icon(
        Icons.format_color_text,
        color: _colorTexto != Colors.white ? _colorTexto : Color(0xFF9E9E9E),
      ),
      color: Color(0xFF1E1E1E),
      itemBuilder: (context) => [
        _buildOpcionColor(Colors.white, 'Blanco'),
        _buildOpcionColor(Color(0xFF26C6DA), 'Azul verde'),
        _buildOpcionColor(Color(0xFF7E57C2), 'Morado'),
        _buildOpcionColor(Color(0xFF2196F3), 'Azul'),
        _buildOpcionColor(Color(0xFF4CAF50), 'Verde'),
        _buildOpcionColor(Color(0xFFFF9800), 'Naranja'),
        _buildOpcionColor(Color(0xFFF44336), 'Rojo'),
      ],
      onSelected: (nuevoColor) {
        setState(() {
          _colorTexto = nuevoColor;
        });
      },
    );
  }

  PopupMenuItem<Color> _buildOpcionColor(Color color, String nombre) {
    return PopupMenuItem(
      value: color,
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.grey,
                width: 1,
              ),
            ),
          ),
          SizedBox(width: 12),
          Text(
            nombre,
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildBotonCategoria() {
    return PopupMenuButton<String>(
      tooltip: 'Categoría',
      icon: Icon(
        Icons.category,
        color: Color(0xFF9E9E9E),
      ),
      color: Color(0xFF1E1E1E),
      itemBuilder: (context) => [
        ..._categorias.map((categoria) => PopupMenuItem(
          value: categoria,
          child: Text(
            categoria,
            style: TextStyle(color: Colors.white),
          ),
        )).toList(),
        PopupMenuItem(
          value: 'nueva_categoria',
          child: Row(
            children: [
              Icon(Icons.add, color: Color(0xFF26C6DA), size: 20),
              SizedBox(width: 8),
              Text(
                'Nueva categoría',
                style: TextStyle(color: Color(0xFF26C6DA)),
              ),
            ],
          ),
        ),
      ],
      onSelected: (categoria) {
        if (categoria == 'nueva_categoria') {
          _mostrarDialogoNuevaCategoria();
        } else {
          setState(() {
            _categoriaSeleccionada = categoria;
          });
          _mostrarMensajeCategoria(categoria);
        }
      },
    );
  }

  void _mostrarDialogoNuevaCategoria() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF1E1E1E),
        title: Text(
          'Nueva Categoría',
          style: TextStyle(color: Color(0xFFE0E0E0)),
        ),
        content: TextField(
          controller: _categoriaController,
          style: TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Nombre de la categoría...',
            hintStyle: TextStyle(color: Color(0xFF9E9E9E)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF7E57C2)),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar', style: TextStyle(color: Color(0xFF9E9E9E))),
          ),
          TextButton(
            onPressed: _agregarCategoria,
            child: Text('Agregar', style: TextStyle(color: Color(0xFF26C6DA))),
          ),
        ],
      ),
    );
  }

  void _agregarCategoria() {
    final nuevaCategoria = _categoriaController.text.trim();
    if (nuevaCategoria.isNotEmpty) {
      setState(() {
        _categorias.add(nuevaCategoria);
        _categoriaSeleccionada = nuevaCategoria;
      });
      _categoriaController.clear();
      Navigator.pop(context);
      _mostrarMensajeCategoria(nuevaCategoria);
    }
  }

  void _mostrarMensajeCategoria(String categoria) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Categoría: $categoria'),
        backgroundColor: Color(0xFF7E57C2),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleNegrita() {
    setState(() {
      _esNegrita = !_esNegrita;
    });
  }

  void _toggleCursiva() {
    setState(() {
      _esCursiva = !_esCursiva;
    });
  }

  void _toggleSubrayado() {
    setState(() {
      _esSubrayado = !_esSubrayado;
    });
  }

  void _guardarNota() {
    final titulo = _tituloController.text.trim();
    final contenido = _contenidoController.text.trim();

    if (titulo.isEmpty && contenido.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('La nota no puede estar vacía'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Crear nueva nota o actualizar existente
    final notaActualizada = Nota(
      id: widget.notaEditar?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: titulo.isEmpty ? 'Nota sin título' : titulo,
      contenido: contenido,
      categoriaId: _categoriaSeleccionada,
      fechaCreacion: widget.notaEditar?.fechaCreacion ?? DateTime.now(),
      fechaActualizacion: DateTime.now(),
      esFavorita: widget.notaEditar?.esFavorita ?? false,
    );

    // Mostrar mensaje de éxito
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.notaEditar != null ? 'Nota actualizada' : 'Nota guardada'),
        backgroundColor: Color(0xFF7E57C2),
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Regresar al menú principal con la nota
    Navigator.pop(context, notaActualizada);
  }

  void _regresarAlMenu() {
    if (_tituloController.text.isNotEmpty || _contenidoController.text.isNotEmpty) {
      _mostrarDialogoSalirSinGuardar();
    } else {
      Navigator.pop(context);
    }
  }

  void _mostrarDialogoSalirSinGuardar() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF1E1E1E),
        title: Text(
          'Salir sin guardar',
          style: TextStyle(color: Color(0xFFE0E0E0)),
        ),
        content: Text(
          'Tienes cambios sin guardar. ¿Estás seguro de que quieres salir?',
          style: TextStyle(color: Color(0xFF9E9E9E)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar', style: TextStyle(color: Color(0xFF26C6DA))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Cerrar diálogo
              Navigator.pop(context); // Regresar al menú
            },
            child: Text('Salir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}