class Etape {
  final String descriptionStatut;
  final String dateHeure;
  final String? paysEtape;

  Etape({
    required this.descriptionStatut,
    required this.dateHeure,
    this.paysEtape,
  });

  factory Etape.fromJson(Map<String, dynamic> json) {
    return Etape(
      descriptionStatut: json['description_statut'],
      dateHeure: json['date_heure'],
      paysEtape: json['pays_etape'],
    );
  }
}

class Colis {
  final int id;
  final String numeroSuivi;
  final String destinataireNom;
  final String destinataireTelephone;
  final String destinationPays;
  final String statutActuel;
  final List<Etape> etapes;

  Colis({
    required this.id,
    required this.numeroSuivi,
    required this.destinataireNom,
    required this.destinataireTelephone,
    required this.destinationPays,
    required this.statutActuel,
    required this.etapes,
  });

  factory Colis.fromJson(Map<String, dynamic> json) {
    var etapesList = json['etapes'] as List;
    List<Etape> etapesObjs = etapesList.map((e) => Etape.fromJson(e)).toList();

    return Colis(
      id: json['id'],
      numeroSuivi: json['numero_suivi'],
      destinataireNom: json['destinataire_nom'],
      destinataireTelephone: json['destinataire_telephone'],
      destinationPays: json['destination_pays'],
      statutActuel: json['statut_actuel'],
      etapes: etapesObjs,
    );
  }

  bool get isDelayed => statutActuel.toLowerCase().contains("alerte") || statutActuel.toLowerCase().contains("retard");
  bool get isDelivered => statutActuel.toLowerCase().contains("livré");
}
