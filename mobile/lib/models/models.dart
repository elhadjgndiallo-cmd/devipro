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
}

class Client {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;

  const Client({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.address = '',
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return (parts[0][0] + parts[1][0]).toUpperCase();
    return name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?';
  }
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

class QuoteLine {
  final String description;
  final double quantity;
  final double unitPrice;

  const QuoteLine({
    required this.description,
    required this.quantity,
    required this.unitPrice,
  });

  double get amount => quantity * unitPrice;
}

class Quote {
  final String id;
  final String number;
  final Client client;
  final DateTime date;
  final List<QuoteLine> items;
  final double taxRate;
  final double discount;
  final QuoteStatus status;

  const Quote({
    required this.id,
    required this.number,
    required this.client,
    required this.date,
    required this.items,
    this.taxRate = 18,
    this.discount = 0,
    this.status = QuoteStatus.brouillon,
  });

  double get subtotal => items.fold(0, (sum, i) => sum + i.amount);
  double get taxAmount => subtotal * taxRate / 100;
  double get total => subtotal + taxAmount - discount;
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
  });

  String get initials {
    final parts = companyName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) return (parts[0][0] + parts[1][0]).toUpperCase();
    return companyName.isNotEmpty ? companyName.substring(0, 1).toUpperCase() : '?';
  }
}

enum TicketStatus { ouvert, resolu }

class SupportTicket {
  final String subject;
  final String company;
  final String timeAgo;
  final TicketStatus status;

  const SupportTicket({
    required this.subject,
    required this.company,
    required this.timeAgo,
    required this.status,
  });
}
