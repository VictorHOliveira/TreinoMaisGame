enum CategoriaItem { powerup, cosmetico }

enum MoedaItem { moedas, gems }

class EfeitoPowerUp {
  final String tipo;
  final int? duracaoMs;
  final double? valor;

  const EfeitoPowerUp({required this.tipo, this.duracaoMs, this.valor});

  factory EfeitoPowerUp.fromJson(Map<String, dynamic> json) => EfeitoPowerUp(
    tipo: json['tipo'] as String,
    duracaoMs: json['duracaoMs'] as int?,
    valor: (json['valor'] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'tipo': tipo,
    if (duracaoMs != null) 'duracaoMs': duracaoMs,
    if (valor != null) 'valor': valor,
  };
}

class ItemLoja {
  final String id;
  final String nome;
  final String descricao;
  final int preco;
  final MoedaItem moeda;
  final String icone;
  final CategoriaItem categoria;
  final int nivelRequerido;
  final EfeitoPowerUp? efeito;

  const ItemLoja({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.preco,
    required this.moeda,
    required this.icone,
    required this.categoria,
    this.nivelRequerido = 1,
    this.efeito,
  });

  factory ItemLoja.fromJson(Map<String, dynamic> json) => ItemLoja(
    id: json['id'] as String,
    nome: json['nome'] as String,
    descricao: json['descricao'] as String,
    preco: json['preco'] as int,
    moeda: MoedaItem.values.firstWhere((e) => e.name == json['moeda']),
    icone: json['icone'] as String,
    categoria: CategoriaItem.values.firstWhere((e) => e.name == json['categoria']),
    nivelRequerido: json['nivelRequerido'] as int? ?? 1,
    efeito: json['efeito'] != null
        ? EfeitoPowerUp.fromJson(json['efeito'] as Map<String, dynamic>)
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'descricao': descricao,
    'preco': preco,
    'moeda': moeda.name,
    'icone': icone,
    'categoria': categoria.name,
    'nivelRequerido': nivelRequerido,
    if (efeito != null) 'efeito': efeito!.toJson(),
  };
}

class ItemComprado {
  final String itemId;
  final String dataCompra;

  const ItemComprado({required this.itemId, required this.dataCompra});

  factory ItemComprado.fromJson(Map<String, dynamic> json) => ItemComprado(
    itemId: json['itemId'] as String,
    dataCompra: json['dataCompra'] as String,
  );

  Map<String, dynamic> toJson() => {'itemId': itemId, 'dataCompra': dataCompra};
}

class PowerUpAtivo {
  final String itemId;
  final String tipo;
  final String ativoEm;
  final String? expiraEm;

  const PowerUpAtivo({
    required this.itemId,
    required this.tipo,
    required this.ativoEm,
    this.expiraEm,
  });

  factory PowerUpAtivo.fromJson(Map<String, dynamic> json) => PowerUpAtivo(
    itemId: json['itemId'] as String,
    tipo: json['tipo'] as String,
    ativoEm: json['ativoEm'] as String,
    expiraEm: json['expiraEm'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'tipo': tipo,
    'ativoEm': ativoEm,
    if (expiraEm != null) 'expiraEm': expiraEm,
  };

  bool get isExpirado {
    if (expiraEm == null) return false;
    return DateTime.parse(expiraEm!).isBefore(DateTime.now());
  }
}

class Inventario {
  final List<ItemComprado> itensComprados;

  const Inventario({this.itensComprados = const []});

  factory Inventario.fromJson(Map<String, dynamic> json) => Inventario(
    itensComprados: (json['itensComprados'] as List?)
            ?.map((i) => ItemComprado.fromJson(i))
            .toList() ??
        [],
  );

  Map<String, dynamic> toJson() => {
    'itensComprados': itensComprados.map((i) => i.toJson()).toList(),
  };
}

const List<Map<String, dynamic>> catalogoItens = [
  {
    'id': 'pocao_dobro',
    'nome': 'Poção do Dobro',
    'descricao': 'Dobra o PE do próximo treino',
    'preco': 200,
    'moeda': 'moedas',
    'icone': 'flask',
    'categoria': 'powerup',
    'nivelRequerido': 1,
    'efeito': {'tipo': 'dobro_pe'},
  },
  {
    'id': 'escudo_streak',
    'nome': 'Escudo de Streak',
    'descricao': 'Protege 1 dia de falta no streak',
    'preco': 500,
    'moeda': 'moedas',
    'icone': 'shield-checkmark',
    'categoria': 'powerup',
    'nivelRequerido': 1,
    'efeito': {'tipo': 'escudo_streak'},
  },
  {
    'id': 'elixir_energia',
    'nome': 'Elixir de Energia',
    'descricao': '+50 PE instantâneo (1x/dia)',
    'preco': 100,
    'moeda': 'moedas',
    'icone': 'flash',
    'categoria': 'powerup',
    'nivelRequerido': 1,
    'efeito': {'tipo': 'elixir_energia', 'valor': 50},
  },
  {
    'id': 'peso_magico',
    'nome': 'Peso Mágico',
    'descricao': '+20% PE em força por 1 hora',
    'preco': 300,
    'moeda': 'moedas',
    'icone': 'barbell',
    'categoria': 'powerup',
    'nivelRequerido': 1,
    'efeito': {'tipo': 'peso_magico', 'duracaoMs': 3600000, 'valor': 0.2},
  },
  {
    'id': 'tenis_velocidade',
    'nome': 'Tênis da Velocidade',
    'descricao': '+20% PE em cardio por 1 hora',
    'preco': 300,
    'moeda': 'moedas',
    'icone': 'walk',
    'categoria': 'powerup',
    'nivelRequerido': 1,
    'efeito': {'tipo': 'tenis_velocidade', 'duracaoMs': 3600000, 'valor': 0.2},
  },
  {
    'id': 'pedra_heroi',
    'nome': 'Pedra do Herói',
    'descricao': 'Dobra XP por 24 horas',
    'preco': 800,
    'moeda': 'moedas',
    'icone': 'diamond',
    'categoria': 'powerup',
    'nivelRequerido': 1,
    'efeito': {'tipo': 'pedra_heroi', 'duracaoMs': 86400000},
  },
  {
    'id': 'bone_vermelho',
    'nome': 'Boné Vermelho',
    'descricao': 'Um boné estiloso para treinar',
    'preco': 300,
    'moeda': 'moedas',
    'icone': 'color-fill',
    'categoria': 'cosmetico',
    'nivelRequerido': 1,
  },
  {
    'id': 'camisa_tank',
    'nome': 'Camisa Tank Top',
    'descricao': 'Mostra seus músculos durante o treino',
    'preco': 400,
    'moeda': 'moedas',
    'icone': 'shirt',
    'categoria': 'cosmetico',
    'nivelRequerido': 1,
  },
  {
    'id': 'espada_madeira',
    'nome': 'Espada de Madeira',
    'descricao': 'Treine como um guerreiro',
    'preco': 500,
    'moeda': 'moedas',
    'icone': 'hardware-chip',
    'categoria': 'cosmetico',
    'nivelRequerido': 1,
  },
  {
    'id': 'escudo_bronze',
    'nome': 'Escudo de Bronze',
    'descricao': 'Proteção e estilo',
    'preco': 600,
    'moeda': 'moedas',
    'icone': 'shield',
    'categoria': 'cosmetico',
    'nivelRequerido': 1,
  },
  {
    'id': 'espada_ferro',
    'nome': 'Espada de Ferro',
    'descricao': 'Arma de verdade para treinos pesados',
    'preco': 800,
    'moeda': 'moedas',
    'icone': 'nuclear',
    'categoria': 'cosmetico',
    'nivelRequerido': 1,
  },
  {
    'id': 'escudo_dourado',
    'nome': 'Escudo Dourado',
    'descricao': 'Brilhante e imponente',
    'preco': 1000,
    'moeda': 'moedas',
    'icone': 'shield-checkmark',
    'categoria': 'cosmetico',
    'nivelRequerido': 1,
  },
  {
    'id': 'coroa_heroi',
    'nome': 'Coroa do Herói',
    'descricao': 'Coroa digna dos maiores guerreiros',
    'preco': 1500,
    'moeda': 'moedas',
    'icone': 'star',
    'categoria': 'cosmetico',
    'nivelRequerido': 1,
  },
  {
    'id': 'montaria_dragao',
    'nome': 'Montaria de Dragão',
    'descricao': 'Viaje sobre as chamas',
    'preco': 2000,
    'moeda': 'moedas',
    'icone': 'rocket',
    'categoria': 'cosmetico',
    'nivelRequerido': 1,
  },
];

List<ItemLoja> obterItensPorCategoria(CategoriaItem categoria) {
  return catalogoItens
      .where((item) => item['categoria'] == categoria.name)
      .map((json) => ItemLoja.fromJson(json))
      .toList();
}

ItemLoja? obterItemPorId(String id) {
  final json = catalogoItens.cast<Map<String, dynamic>?>().firstWhere(
    (item) => item?['id'] == id,
    orElse: () => null,
  );
  return json != null ? ItemLoja.fromJson(json) : null;
}
