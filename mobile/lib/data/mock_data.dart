import '../models/models.dart';

/// Données de démonstration — mêmes noms/montants que le prototype HTML,
/// utilisées tant que l'API Django n'est pas branchée (voir services/api_service.dart).
class MockData {
  MockData._();

  static const clients = [
    Client(id: '1', name: 'Fatoumata Camara', phone: '+224 622 00 11 22'),
    Client(id: '2', name: 'Ibrahima Bah', phone: '+224 655 44 33 22'),
    Client(id: '3', name: 'Aïssatou Sow', phone: '+224 664 12 34 56'),
    Client(id: '4', name: 'Mariame Condé', phone: '+224 611 98 76 54'),
    Client(id: '5', name: 'Ousmane Diallo', phone: '+224 628 45 67 89'),
  ];

  static const services = [
    ServiceItem(id: '1', name: 'Installation électrique', unit: "à l'heure", unitPrice: 150000),
    ServiceItem(id: '2', name: 'Câblage réseau', unit: 'au forfait', unitPrice: 320000),
    ServiceItem(id: '3', name: 'Maintenance climatiseur', unit: 'pièce', unitPrice: 200000),
    ServiceItem(id: '4', name: 'Recharge gaz climatiseur', unit: 'unité', unitPrice: 180000),
    ServiceItem(id: '5', name: 'Développement site vitrine', unit: 'forfait', unitPrice: 3500000),
    ServiceItem(id: '6', name: 'Déplacement technicien', unit: 'course', unitPrice: 200000),
  ];

  static List<Quote> quotes = [
    Quote(
      id: '14',
      number: 'DV-2026-014',
      client: clients[0],
      date: DateTime(2026, 7, 2),
      items: const [QuoteLine(description: 'Installation électrique', quantity: 3, unitPrice: 700000)],
      status: QuoteStatus.envoye,
    ),
    Quote(
      id: '13',
      number: 'DV-2026-013',
      client: clients[1],
      date: DateTime(2026, 6, 29),
      items: const [
        QuoteLine(description: 'Maintenance climatiseur', quantity: 2, unitPrice: 200000),
        QuoteLine(description: 'Recharge gaz', quantity: 1, unitPrice: 180000),
        QuoteLine(description: 'Déplacement', quantity: 1, unitPrice: 200000),
      ],
      status: QuoteStatus.paye,
    ),
    Quote(
      id: '12',
      number: 'DV-2026-012',
      client: clients[2],
      date: DateTime(2026, 6, 27),
      items: const [QuoteLine(description: 'Développement site vitrine', quantity: 1, unitPrice: 4100000)],
      status: QuoteStatus.brouillon,
    ),
    Quote(
      id: '11',
      number: 'DV-2026-011',
      client: clients[4],
      date: DateTime(2026, 6, 24),
      items: const [QuoteLine(description: 'Déplacement technicien', quantity: 3, unitPrice: 203333)],
      status: QuoteStatus.refuse,
    ),
    Quote(
      id: '10',
      number: 'DV-2026-010',
      client: clients[3],
      date: DateTime(2026, 6, 20),
      items: const [QuoteLine(description: 'Installation électrique', quantity: 9, unitPrice: 150000)],
      status: QuoteStatus.paye,
    ),
  ];

  static final companies = [
    CompanyAccount(
      id: '1',
      companyName: 'MEDO SARL',
      ownerName: 'Mamadou Diallo',
      email: 'mamadou@medosarl.gn',
      phone: '+224 6XX XX XX XX',
      status: CompanyStatus.active,
      joinedAt: DateTime(2026, 7, 1),
      quotesCount: 14,
      revenue: 18400000,
    ),
    CompanyAccount(
      id: '2',
      companyName: 'Kaba Transport',
      ownerName: 'Sekou Kaba',
      status: CompanyStatus.pending,
      joinedAt: DateTime(2026, 6, 29),
      quotesCount: 0,
    ),
    CompanyAccount(
      id: '3',
      companyName: 'Bâti Électro',
      ownerName: 'Alpha Barry',
      status: CompanyStatus.active,
      joinedAt: DateTime(2026, 6, 27),
      quotesCount: 61,
    ),
    CompanyAccount(
      id: '4',
      companyName: 'Conakry Glass',
      ownerName: 'Binta Sylla',
      status: CompanyStatus.suspended,
      joinedAt: DateTime(2026, 6, 10),
      quotesCount: 8,
    ),
  ];

  static final tickets = [
    SupportTicket(
      id: '1',
      subject: 'PDF ne se génère pas',
      company: 'Bâti Électro',
      createdAt: DateTime(2026, 12, 24, 16),
      status: TicketStatus.ouvert,
    ),
    SupportTicket(
      id: '2',
      subject: 'Erreur de connexion',
      company: 'Conakry Glass',
      createdAt: DateTime(2026, 12, 24, 13),
      status: TicketStatus.ouvert,
    ),
    SupportTicket(
      id: '3',
      subject: 'Demande de suppression de compte',
      company: 'Kaba Transport',
      createdAt: DateTime(2026, 12, 23),
      status: TicketStatus.resolu,
    ),
  ];

  static const monthlyRevenue = [0.38, 0.52, 0.44, 0.66, 0.58, 0.88];
  static const monthLabels = ['Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil'];
}
