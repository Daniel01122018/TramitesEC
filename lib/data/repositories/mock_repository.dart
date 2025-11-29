import '../../domain/models/tramite_model.dart';

class MockRepository {
  List<Tramite> getTramites() {
    return [
      Tramite(
        id: "licencia_tipo_b_renovacion",
        titulo: "Renovación de Licencia Tipo B",
        institucion: "ANT",
        institucionLogoUrl: "assets/logos/ant.png",
        categoria: "Vehículos",
        esTendencia: true,
        ultimaActualizacion: "2025-11-20",
        publicoObjetivo: ["Personas Naturales", "Extranjeros"],
        costos: [
          Costo(descripcion: "Costo trámite", valor: 68.00, moneda: "USD")
        ],
        descargasYRecursos: [
          Recurso(
              titulo: "Formulario Solicitud",
              tipo: "PDF",
              url: "https://www.ant.gob.ec/form.pdf"),
          Recurso(
              titulo: "Simulador Examen",
              tipo: "WEB",
              url: "https://www.ant.gob.ec/simulador")
        ],
        agenciasHabilitadas: [
          Agencia(
              nombre: "Agencia Occidental",
              ciudad: "Quito",
              direccion: "Av. Occidental y Mariana de Jesús",
              horario: "08:00 - 16:45",
              googleMapsUrl: "https://goo.gl/maps/example")
        ],
        requisitos: [
          Requisito(
              item: "Examen psicosensométrico",
              esObligatorio: true,
              tip: "Hacerlo en escuelas autorizadas."),
          Requisito(item: "Cédula original", esObligatorio: true)
        ],
        pasosMarkdown:
            "1. **Pago de multas:** Revisa en [ANT en línea](https://ant.gob.ec).\n2. **Generar Orden:** Imprime la orden de pago.\n3. **Turno:** Agenda tu cita.",
        adsConfig: AdsConfig(
            mostrarBannerNativo: true,
            textoAd: "¿Necesitas ayuda con el turno? Contáctanos."),
      ),
      Tramite(
        id: "renovacion_cedula",
        titulo: "Renovación de Cédula",
        institucion: "Registro Civil",
        institucionLogoUrl: "assets/logos/registrocivil.png",
        categoria: "Identidad",
        esTendencia: true,
        ultimaActualizacion: "2025-10-15",
        publicoObjetivo: ["Ciudadanos Ecuatorianos"],
        costos: [
          Costo(descripcion: "Renovación", valor: 16.00, moneda: "USD")
        ],
        descargasYRecursos: [
          Recurso(
              titulo: "Agendar Turno",
              tipo: "WEB",
              url: "https://www.registrocivil.gob.ec/turno")
        ],
        agenciasHabilitadas: [
          Agencia(
              nombre: "Matriz Iñaquito",
              ciudad: "Quito",
              direccion: "Av. Amazonas y Naciones Unidas",
              horario: "08:00 - 17:00",
              googleMapsUrl: "https://goo.gl/maps/rc_inaquito")
        ],
        requisitos: [
          Requisito(item: "Cédula anterior (si la tiene)", esObligatorio: false),
          Requisito(item: "Comprobante de pago", esObligatorio: true)
        ],
        pasosMarkdown:
            "1. **Agendar Turno:** Ingresa a la agencia virtual.\n2. **Pagar:** Realiza el pago en línea o banco.\n3. **Acudir:** Asiste 15 minutos antes.",
        adsConfig: AdsConfig(
            mostrarBannerNativo: false, textoAd: ""),
      ),
      Tramite(
        id: "apertura_ruc_naturales",
        titulo: "Apertura de RUC (Personas Naturales)",
        institucion: "SRI",
        institucionLogoUrl: "assets/logos/sri.png",
        categoria: "Legal",
        esTendencia: false,
        ultimaActualizacion: "2025-09-01",
        publicoObjetivo: ["Emprendedores", "Profesionales"],
        costos: [
          Costo(descripcion: "Trámite", valor: 0.00, moneda: "USD")
        ],
        descargasYRecursos: [
          Recurso(
              titulo: "SRI en Línea",
              tipo: "WEB",
              url: "https://srienlinea.sri.gob.ec")
        ],
        agenciasHabilitadas: [
          Agencia(
              nombre: "Plataforma Gubernamental Norte",
              ciudad: "Quito",
              direccion: "Av. Amazonas y Unión Nacional de Periodistas",
              horario: "08:00 - 17:00",
              googleMapsUrl: "https://goo.gl/maps/sri_norte")
        ],
        requisitos: [
          Requisito(item: "Cédula de identidad", esObligatorio: true),
          Requisito(item: "Clave de acceso a SRI en Línea", esObligatorio: true)
        ],
        pasosMarkdown:
            "1. **Ingresar:** Accede a SRI en Línea con tu clave.\n2. **RUC:** Selecciona la opción RUC -> Apertura.\n3. **Datos:** Llena la información de actividad económica.",
        adsConfig: AdsConfig(
            mostrarBannerNativo: true, textoAd: "Asesoría contable para tu negocio."),
      ),
      Tramite(
        id: "certificado_antecedentes_penales",
        titulo: "Certificado de Antecedentes Penales",
        institucion: "Ministerio de Gobierno",
        institucionLogoUrl: "assets/logos/ministerio_gobierno.png",
        categoria: "Legal",
        esTendencia: true,
        ultimaActualizacion: "2025-11-25",
        publicoObjetivo: ["Todo Público"],
        costos: [
          Costo(descripcion: "Certificado", valor: 0.00, moneda: "USD")
        ],
        descargasYRecursos: [
          Recurso(
              titulo: "Descargar Certificado",
              tipo: "WEB",
              url: "https://certificados.ministeriodegobierno.gob.ec")
        ],
        agenciasHabilitadas: [], // Es 100% online
        requisitos: [
          Requisito(item: "Cédula de identidad", esObligatorio: true)
        ],
        pasosMarkdown:
            "1. **Sitio Web:** Ingresa al portal del Ministerio.\n2. **Consultar:** Digita tu número de cédula.\n3. **Descargar:** El certificado se genera en PDF.",
        adsConfig: AdsConfig(
            mostrarBannerNativo: false, textoAd: ""),
      ),
      Tramite(
        id: "prestamo_quirografario",
        titulo: "Préstamo Quirografario",
        institucion: "BIESS",
        institucionLogoUrl: "assets/logos/biess.png",
        categoria: "Vivienda", // O Finanzas, pero usaremos Vivienda por ahora o agregamos Finanzas al enum si fuera necesario, pero el prompt decia: Vehiculos, Identidad, Vivienda, Legal, Salud. Pondre Vivienda o Legal. Pondre Legal.
        esTendencia: true,
        ultimaActualizacion: "2025-11-10",
        publicoObjetivo: ["Afiliados", "Jubilados"],
        costos: [
          Costo(descripcion: "Interés", valor: 0.00, moneda: "Variable")
        ],
        descargasYRecursos: [
          Recurso(
              titulo: "Solicitar Préstamo",
              tipo: "WEB",
              url: "https://www.biess.fin.ec")
        ],
        agenciasHabilitadas: [
          Agencia(
              nombre: "Matriz BIESS",
              ciudad: "Quito",
              direccion: "Av. Amazonas y República",
              horario: "08:30 - 17:00",
              googleMapsUrl: "https://goo.gl/maps/biess")
        ],
        requisitos: [
          Requisito(item: "36 aportaciones", esObligatorio: true),
          Requisito(item: "No tener mora patronal", esObligatorio: true)
        ],
        pasosMarkdown:
            "1. **Ingresar:** Accede al sistema del BIESS.\n2. **Simular:** Calcula tu monto y plazo.\n3. **Aprobar:** Acepta las condiciones.",
        adsConfig: AdsConfig(
            mostrarBannerNativo: true, textoAd: "¿Buscas invertir tu préstamo?"),
      ),
    ];
  }
}
