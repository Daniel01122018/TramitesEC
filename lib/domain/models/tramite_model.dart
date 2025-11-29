class Tramite {
  final String id;
  final String titulo;
  final String institucion;
  final String institucionLogoUrl;
  final String categoria; // Vehículos, Identidad, Vivienda, Legal, Salud
  final bool esTendencia;
  final String ultimaActualizacion;
  final List<String> publicoObjetivo;
  final List<Costo> costos;
  final List<Recurso> descargasYRecursos;
  final List<Agencia> agenciasHabilitadas;
  final List<Requisito> requisitos;
  final String pasosMarkdown;
  final AdsConfig adsConfig;

  Tramite({
    required this.id,
    required this.titulo,
    required this.institucion,
    required this.institucionLogoUrl,
    required this.categoria,
    required this.esTendencia,
    required this.ultimaActualizacion,
    required this.publicoObjetivo,
    required this.costos,
    required this.descargasYRecursos,
    required this.agenciasHabilitadas,
    required this.requisitos,
    required this.pasosMarkdown,
    required this.adsConfig,
  });

  factory Tramite.fromJson(Map<String, dynamic> json) {
    return Tramite(
      id: json['id'],
      titulo: json['titulo'],
      institucion: json['institucion'],
      institucionLogoUrl: json['institucion_logo_url'],
      categoria: json['categoria'],
      esTendencia: json['es_tendencia'],
      ultimaActualizacion: json['ultima_actualizacion'],
      publicoObjetivo: List<String>.from(json['publico_objetivo']),
      costos: (json['costos'] as List).map((e) => Costo.fromJson(e)).toList(),
      descargasYRecursos: (json['descargas_y_recursos'] as List)
          .map((e) => Recurso.fromJson(e))
          .toList(),
      agenciasHabilitadas: (json['agencias_habilitadas'] as List)
          .map((e) => Agencia.fromJson(e))
          .toList(),
      requisitos: (json['requisitos'] as List)
          .map((e) => Requisito.fromJson(e))
          .toList(),
      pasosMarkdown: json['pasos_markdown'],
      adsConfig: AdsConfig.fromJson(json['ads_config']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'institucion': institucion,
      'institucion_logo_url': institucionLogoUrl,
      'categoria': categoria,
      'es_tendencia': esTendencia,
      'ultima_actualizacion': ultimaActualizacion,
      'publico_objetivo': publicoObjetivo,
      'costos': costos.map((e) => e.toJson()).toList(),
      'descargas_y_recursos': descargasYRecursos.map((e) => e.toJson()).toList(),
      'agencias_habilitadas': agenciasHabilitadas.map((e) => e.toJson()).toList(),
      'requisitos': requisitos.map((e) => e.toJson()).toList(),
      'pasos_markdown': pasosMarkdown,
      'ads_config': adsConfig.toJson(),
    };
  }
}

class Costo {
  final String descripcion;
  final double valor;
  final String moneda;

  Costo({
    required this.descripcion,
    required this.valor,
    required this.moneda,
  });

  factory Costo.fromJson(Map<String, dynamic> json) {
    return Costo(
      descripcion: json['descripcion'],
      valor: (json['valor'] as num).toDouble(),
      moneda: json['moneda'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'descripcion': descripcion,
      'valor': valor,
      'moneda': moneda,
    };
  }
}

class Recurso {
  final String titulo;
  final String tipo;
  final String url;

  Recurso({
    required this.titulo,
    required this.tipo,
    required this.url,
  });

  factory Recurso.fromJson(Map<String, dynamic> json) {
    return Recurso(
      titulo: json['titulo'],
      tipo: json['tipo'],
      url: json['url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'titulo': titulo,
      'tipo': tipo,
      'url': url,
    };
  }
}

class Agencia {
  final String nombre;
  final String ciudad;
  final String direccion;
  final String horario;
  final String googleMapsUrl;

  Agencia({
    required this.nombre,
    required this.ciudad,
    required this.direccion,
    required this.horario,
    required this.googleMapsUrl,
  });

  factory Agencia.fromJson(Map<String, dynamic> json) {
    return Agencia(
      nombre: json['nombre'],
      ciudad: json['ciudad'],
      direccion: json['direccion'],
      horario: json['horario'],
      googleMapsUrl: json['google_maps_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'ciudad': ciudad,
      'direccion': direccion,
      'horario': horario,
      'google_maps_url': googleMapsUrl,
    };
  }
}

class Requisito {
  final String item;
  final bool esObligatorio;
  final String? tip;

  Requisito({
    required this.item,
    required this.esObligatorio,
    this.tip,
  });

  factory Requisito.fromJson(Map<String, dynamic> json) {
    return Requisito(
      item: json['item'],
      esObligatorio: json['es_obligatorio'],
      tip: json['tip'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item': item,
      'es_obligatorio': esObligatorio,
      'tip': tip,
    };
  }
}

class AdsConfig {
  final bool mostrarBannerNativo;
  final String textoAd;

  AdsConfig({
    required this.mostrarBannerNativo,
    required this.textoAd,
  });

  factory AdsConfig.fromJson(Map<String, dynamic> json) {
    return AdsConfig(
      mostrarBannerNativo: json['mostrar_banner_nativo'],
      textoAd: json['texto_ad'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mostrar_banner_nativo': mostrarBannerNativo,
      'texto_ad': textoAd,
    };
  }
}
