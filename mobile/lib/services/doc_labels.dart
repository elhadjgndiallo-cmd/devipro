class DocLabels {
  final bool english;
  const DocLabels(this.english);

  String get billFrom => english ? 'Bill from' : 'Facturé par';
  String get billTo => english ? 'Bill to' : 'Facturé à';
  String get description => english ? 'Description' : 'Description';
  String get qty => english ? 'QTY' : 'Qté';
  String get price => english ? 'Price' : 'Prix';
  String get tax => english ? 'Tax' : 'TVA';
  String get amount => english ? 'Amount' : 'Montant';
  String get subtotal => english ? 'Subtotal' : 'Sous-total';
  String get total => english ? 'Total' : 'Total';
  String get due => english ? 'Due upon receipt' : 'Payable à réception';
  String get issued => english ? 'Issued' : 'Émis le';
  String get paid => english ? 'Paid' : 'Payé';
  String get thanks => english
      ? 'Thank you for your business.'
      : 'Merci de votre confiance.';
  String get dueNote => english
      ? 'Please pay upon receipt.'
      : 'Facture à régler à réception.';
  String get confirm => english ? 'Please confirm this quote.' : 'Merci de votre confirmation.';
  String get partnership => english ? 'Proposed partnership' : 'Formule de partenariat proposée';
  String get license => english ? 'Plan' : 'Type de licence';
}

String formatDocDate(DateTime d) {
  final dd = d.day.toString().padLeft(2, '0');
  final mm = d.month.toString().padLeft(2, '0');
  return '$dd/$mm/${d.year}';
}
