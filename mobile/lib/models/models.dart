enum DocKind { devis, offre }

extension DocKindX on DocKind {
  String get apiValue => name;

  String get label => this == DocKind.offre ? 'Offre' : 'Devis';

  String get title => this == DocKind.offre ? 'OFFRE' : 'DEVIS';

  static DocKind fromApi(String? value) =>
      value == 'offre' ? DocKind.offre : DocKind.devis;
}

enum QuoteStatus { brouillon, envoye, accepte, refuse, paye }

extension QuoteStatusX on QuoteStatus {
  String get label {
    switch (this) {
      case QuoteStatus.brouillon:
        return 'Brouillon';
      case QuoteStatus.envoye:
        return 'Envoyé';
      case QuoteStatus.accepte:
        return 'Accepté';
      case QuoteStatus.refuse:
        return 'Refusé';
      case QuoteStatus.paye:
        return 'Payé';
    }
  }
}

enum CompanyStatus { pending, active, suspended }

extension CompanyStatusX on CompanyStatus {
  String get label {
    switch (this) {
      case CompanyStatus.pending:
        return 'En attente';
      case CompanyStatus.active:
        return 'Actif';
      case CompanyStatus.suspended:
        return 'Suspendu';
    }
  }

  static CompanyStatus fromApi(String? value) {
    switch (value) {
      case 'active':
        return CompanyStatus.active;
      case 'suspended':
        return CompanyStatus.suspended;
      default:
        return CompanyStatus.pending;
    }
  }
}

class Client {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String businessName;

  const Client({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.address = '',
    this.businessName = '',
  });

  factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        address: json['address']?.toString() ?? '',
        businessName: json['business_name']?.toString() ?? '',
      );

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return (parts[0][0] + parts[1][0]).toUpperCase();
    return name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';
  }

  List<String> get contactLines => [
        if (phone.trim().isNotEmpty) phone.trim(),
        if (address.trim().isNotEmpty) address.trim(),
      ];
}

class ServiceItem {
  final String id;
  final String name;
  final String unit;
  final double unitPrice;

  const ServiceItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.unitPrice,
  });
}

class OfferSection {
  final String heading;
  final String body;
  const OfferSection({this.heading = '', this.body = ''});

  factory OfferSection.fromJson(Map<String, dynamic> json) => OfferSection(
        heading: json['heading']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
      );

  Map<String, String> toJson() => {'heading': heading, 'body': body};
}

class QuoteLine {
  final String label;
  final String description;
  final String unit;
  final double quantity;
  final double unitPrice;

  const QuoteLine({
    this.label = '',
    required this.description,
    this.unit = '',
    required this.quantity,
    required this.unitPrice,
  });

  factory QuoteLine.fromJson(Map<String, dynamic> json) => QuoteLine(
        label: json['label']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        unit: json['unit']?.toString() ?? '',
        quantity: double.tryParse('${json['quantity']}') ?? 1,
        unitPrice: double.tryParse('${json['unit_price'] ?? json['unitPrice']}') ?? 0,
      );

  double get amount => quantity * unitPrice;
}

class Quote {
  final String id;
  final String number;
  final DocKind kind;
  final Client client;
  final DateTime date;
  final List<QuoteLine> items;
  final List<OfferSection> sections;
  final String offerTitle;
  final double taxRate;
  final double discount;
  final QuoteStatus status;
  final String? invoiceId;
  final String? invoiceNumber;

  const Quote({
    required this.id,
    required this.number,
    required this.client,
    required this.date,
    required this.items,
    this.sections = const [],
    this.offerTitle = '',
    this.kind = DocKind.devis,
    this.taxRate = 18,
    this.discount = 0,
    this.status = QuoteStatus.brouillon,
    this.invoiceId,
    this.invoiceNumber,
  });

  bool get isOffer => kind == DocKind.offre;
  bool get hasInvoice => invoiceId != null && invoiceId!.isNotEmpty;

  String heading({bool isInvoice = false}) {
    if (isInvoice) return 'FACTURE';
    return kind.title;
  }

  String clientLabel({bool isInvoice = false, bool english = false}) {
    if (english) {
      if (isInvoice) return 'Billed to';
      return isOffer ? 'Offered to' : 'Quoted to';
    }
    if (isInvoice) return 'Facturé à';
    return isOffer ? 'Proposé à' : 'Destinataire';
  }

  double get subtotal => items.fold(0, (sum, i) => sum + i.amount);
  double get taxAmount => subtotal * taxRate / 100;
  double get total => subtotal + taxAmount - discount;

  factory Quote.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <QuoteLine>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          items.add(QuoteLine.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    final rawSections = json['offer_sections'];
    final sections = <OfferSection>[];
    if (rawSections is List) {
      for (final item in rawSections) {
        if (item is Map) {
          sections.add(OfferSection.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    final statusName = json['status']?.toString() ?? 'brouillon';
    final status = QuoteStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => QuoteStatus.brouillon,
    );
    DateTime date;
    try {
      date = DateTime.parse(json['date'].toString());
    } catch (_) {
      date = DateTime.now();
    }
    return Quote(
      id: json['id']?.toString() ?? '',
      number: json['number']?.toString() ?? '',
      kind: DocKindX.fromApi(json['kind']?.toString()),
      client: Client(
        id: json['client']?.toString() ?? '',
        name: json['client_name']?.toString() ?? '',
        phone: json['client_phone']?.toString() ?? '',
        address: json['client_address']?.toString() ?? '',
        email: json['client_email']?.toString() ?? '',
      ),
      date: date,
      items: items,
      sections: sections,
      offerTitle: json['offer_title']?.toString() ?? '',
      taxRate: double.tryParse('${json['tax_rate']}') ?? 0,
      discount: double.tryParse('${json['discount']}') ?? 0,
      status: status,
      invoiceId: json['invoice_id']?.toString(),
      invoiceNumber: json['invoice_number']?.toString(),
    );
  }
}

enum InvoiceStatus { nonPaye, partiel, paye }

extension InvoiceStatusX on InvoiceStatus {
  String get label {
    switch (this) {
      case InvoiceStatus.nonPaye:
        return 'Non payée';
      case InvoiceStatus.partiel:
        return 'Partiel';
      case InvoiceStatus.paye:
        return 'Payée';
    }
  }

  static InvoiceStatus fromApi(String? value) {
    switch (value) {
      case 'paye':
        return InvoiceStatus.paye;
      case 'partiel':
        return InvoiceStatus.partiel;
      default:
        return InvoiceStatus.nonPaye;
    }
  }
}

class PaymentRecord {
  final String id;
  final double amount;
  final DateTime date;
  final String method;

  const PaymentRecord({
    required this.id,
    required this.amount,
    required this.date,
    this.method = '',
  });

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    DateTime date;
    try {
      date = DateTime.parse(json['date'].toString());
    } catch (_) {
      date = DateTime.now();
    }
    return PaymentRecord(
      id: json['id']?.toString() ?? '',
      amount: double.tryParse('${json['amount']}') ?? 0,
      date: date,
      method: json['method']?.toString() ?? '',
    );
  }
}

class InvoiceDoc {
  final String id;
  final String number;
  final String quoteId;
  final String clientName;
  final double total;
  final InvoiceStatus status;
  final DateTime issuedAt;
  final double amountPaid;
  final double balanceDue;
  final Quote quote;
  final List<PaymentRecord> payments;

  const InvoiceDoc({
    required this.id,
    required this.number,
    required this.quoteId,
    required this.clientName,
    required this.total,
    required this.status,
    required this.issuedAt,
    required this.amountPaid,
    required this.balanceDue,
    required this.quote,
    this.payments = const [],
  });

  bool get isPaid => status == InvoiceStatus.paye || balanceDue <= 0;

  factory InvoiceDoc.fromJson(Map<String, dynamic> json) {
    Quote quote;
    final detail = json['quote_detail'];
    if (detail is Map) {
      quote = Quote.fromJson(Map<String, dynamic>.from(detail));
    } else {
      quote = Quote(
        id: json['quote']?.toString() ?? '',
        number: json['quote_number']?.toString() ?? '',
        client: Client(
          id: '',
          name: json['client_name']?.toString() ?? '',
          phone: json['client_phone']?.toString() ?? '',
          address: json['client_address']?.toString() ?? '',
        ),
        date: DateTime.now(),
        items: const [],
      );
    }
    final rawPayments = json['payments'];
    final payments = <PaymentRecord>[];
    if (rawPayments is List) {
      for (final item in rawPayments) {
        if (item is Map) {
          payments.add(PaymentRecord.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    DateTime issuedAt;
    try {
      issuedAt = DateTime.parse(json['issued_at'].toString());
    } catch (_) {
      issuedAt = DateTime.now();
    }
    return InvoiceDoc(
      id: json['id']?.toString() ?? '',
      number: json['number']?.toString() ?? '',
      quoteId: json['quote']?.toString() ?? quote.id,
      clientName: json['client_name']?.toString() ?? quote.client.name,
      total: double.tryParse('${json['total']}') ?? quote.total,
      status: InvoiceStatusX.fromApi(json['status']?.toString()),
      issuedAt: issuedAt,
      amountPaid: double.tryParse('${json['amount_paid']}') ?? 0,
      balanceDue: double.tryParse('${json['balance_due']}') ?? 0,
      quote: quote,
      payments: payments,
    );
  }
}

class CompanyAccount {
  final String id;
  final String companyName;
  final String ownerName;
  final String email;
  final String phone;
  final CompanyStatus status;
  final DateTime joinedAt;
  final int quotesCount;
  final double revenue;
  final bool isStaff;
  final DateTime? activeUntil;
  final String profileKind;

  const CompanyAccount({
    required this.id,
    required this.companyName,
    required this.ownerName,
    this.email = '',
    this.phone = '',
    this.status = CompanyStatus.pending,
    required this.joinedAt,
    this.quotesCount = 0,
    this.revenue = 0,
    this.isStaff = false,
    this.activeUntil,
    this.profileKind = 'prestataire',
  });

  bool get isMerchant => profileKind == 'commercant';

  String get profileKindLabel =>
      isMerchant ? 'Commerçant' : 'Prestataire';

  factory CompanyAccount.fromJson(Map<String, dynamic> json) {
    DateTime joined = DateTime.now();
    final rawJoined = json['created_at']?.toString();
    if (rawJoined != null) joined = DateTime.tryParse(rawJoined) ?? joined;
    DateTime? until;
    final rawUntil = json['active_until']?.toString();
    if (rawUntil != null && rawUntil.isNotEmpty && rawUntil != 'null') {
      until = DateTime.tryParse(rawUntil);
    }
    return CompanyAccount(
      id: json['id']?.toString() ?? '',
      companyName: json['company_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      email: json['owner_email']?.toString() ?? json['email']?.toString() ?? '',
      phone: json['owner_phone']?.toString() ?? json['phone']?.toString() ?? '',
      status: CompanyStatusX.fromApi(json['status']?.toString()),
      joinedAt: joined,
      quotesCount: int.tryParse('${json['quotes_count'] ?? 0}') ?? 0,
      revenue: double.tryParse('${json['total_revenue'] ?? 0}') ?? 0,
      isStaff: json['is_staff'] == true,
      activeUntil: until,
      profileKind: json['profile_kind']?.toString() == 'commercant' ? 'commercant' : 'prestataire',
    );
  }

  CompanyAccount copyWith({
    String? companyName,
    String? ownerName,
    String? email,
    String? phone,
    CompanyStatus? status,
    bool? isStaff,
    DateTime? activeUntil,
    bool clearActiveUntil = false,
  }) {
    return CompanyAccount(
      id: id,
      companyName: companyName ?? this.companyName,
      ownerName: ownerName ?? this.ownerName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      joinedAt: joinedAt,
      quotesCount: quotesCount,
      revenue: revenue,
      isStaff: isStaff ?? this.isStaff,
      activeUntil: clearActiveUntil ? null : (activeUntil ?? this.activeUntil),
      profileKind: profileKind,
    );
  }

  String get initials {
    final parts = companyName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return (parts[0][0] + parts[1][0]).toUpperCase();
    return companyName.isNotEmpty ? companyName.substring(0, 1).toUpperCase() : '?';
  }
}

enum DocShape { classic, rounded, modern, stripe, elegant, minimal, bold, frame, split, stamp }

extension DocShapeX on DocShape {
  String get apiValue => name;
  String get label {
    switch (this) {
      case DocShape.classic:
        return 'Classique';
      case DocShape.rounded:
        return 'Arrondi';
      case DocShape.modern:
        return 'Bandeau';
      case DocShape.stripe:
        return 'Bande';
      case DocShape.elegant:
        return 'Élégant';
      case DocShape.minimal:
        return 'Minimal';
      case DocShape.bold:
        return 'Contraste';
      case DocShape.frame:
        return 'Cadre';
      case DocShape.split:
        return 'Duo';
      case DocShape.stamp:
        return 'Cachet';
    }
  }

  static DocShape fromApi(String? value) {
    return DocShape.values.firstWhere(
      (s) => s.name == value,
      orElse: () => DocShape.classic,
    );
  }
}

class CompanyProfile {
  final String id;
  final String companyName;
  final String logoUrl;
  final String address;
  final String phone;
  final String email;
  final String rccmNif;
  final String currency;
  final String language;
  final String brandColor;
  final String accentColor;
  final DocShape docShape;
  final String ownerName;

  const CompanyProfile({
    this.id = '',
    this.companyName = '',
    this.logoUrl = '',
    this.address = '',
    this.phone = '',
    this.email = '',
    this.rccmNif = '',
    this.currency = 'GNF',
    this.language = 'fr',
    this.brandColor = '#1B2A4A',
    this.accentColor = '#C68A1F',
    this.docShape = DocShape.classic,
    this.ownerName = '',
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    final logo = json['logo_url'] ?? json['logo'];
    return CompanyProfile(
      id: json['id']?.toString() ?? '',
      companyName: json['company_name']?.toString() ?? '',
      logoUrl: logo?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      rccmNif: json['rccm_nif']?.toString() ?? '',
      currency: json['currency']?.toString() ?? 'GNF',
      language: json['language']?.toString() ?? 'fr',
      brandColor: json['brand_color']?.toString() ?? '#1B2A4A',
      accentColor: json['accent_color']?.toString() ?? '#C68A1F',
      docShape: DocShapeX.fromApi(json['doc_shape']?.toString()),
      ownerName: json['owner_name']?.toString() ?? '',
    );
  }

  String get initials {
    final parts = companyName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return (parts[0][0] + parts[1][0]).toUpperCase();
    return companyName.isNotEmpty ? companyName.substring(0, 1).toUpperCase() : 'D';
  }
}

enum TicketStatus { ouvert, resolu }

class SupportTicket {
  final String id;
  final String subject;
  final String message;
  final String company;
  final DateTime createdAt;
  final TicketStatus status;

  const SupportTicket({
    required this.id,
    required this.subject,
    this.message = '',
    required this.company,
    required this.createdAt,
    required this.status,
  });

  String get timeAgo {
    final d = DateTime.now().difference(createdAt.toLocal());
    if (d.inMinutes < 1) return "à l'instant";
    if (d.inMinutes < 60) return 'il y a ${d.inMinutes} min';
    if (d.inHours < 24) return 'il y a ${d.inHours} h';
    if (d.inDays == 1) return 'hier';
    if (d.inDays < 7) return 'il y a ${d.inDays} j';
    final local = createdAt.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    final statusRaw = json['status']?.toString() ?? 'ouvert';
    return SupportTicket(
      id: json['id']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      company: json['company_name']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      status: statusRaw == 'resolu' ? TicketStatus.resolu : TicketStatus.ouvert,
    );
  }

  SupportTicket copyWith({TicketStatus? status}) {
    return SupportTicket(
      id: id,
      subject: subject,
      message: message,
      company: company,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }
}
