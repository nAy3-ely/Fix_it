String imagenPorCategoria(String categoria) {
  switch (categoria) {
    case "Plomería":
      return "assets/images/plomeria.jpg";

    case "Electricidad":
      return "assets/images/electricidad.jpg";

    case "Carpintería":
      return "assets/images/carpinteria.jpg";

    case "Asistencia Doméstica":
      return "assets/images/domestica.jpg";

    case "Cerrajería":
      return "assets/images/cerrajeria.jpg";

    case "Jardinería":
      return "assets/images/jardineria.jpg";

    default:
      return "assets/images/default.jpg"; // por si acaso
  }
}
