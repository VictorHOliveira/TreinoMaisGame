import 'package:treino_mais/models/gamification.dart';
import 'package:treino_mais/models/store.dart';

class ResultadoCompra {
  final bool sucesso;
  final String? erro;
  final Personagem personagem;
  final Inventario inventario;

  const ResultadoCompra({
    required this.sucesso,
    this.erro,
    required this.personagem,
    required this.inventario,
  });
}

bool podeComprar(ItemLoja item, Personagem personagem, Inventario inventario) {
  if (item.moeda == MoedaItem.moedas && personagem.moedas < item.preco) return false;
  if (item.moeda == MoedaItem.gems && personagem.gems < item.preco) return false;
  if (personagem.nivel < item.nivelRequerido) return false;
  if (jaPossui(item.id, inventario)) return false;
  return true;
}

bool jaPossui(String itemId, Inventario inventario) {
  return inventario.itensComprados.any((i) => i.itemId == itemId);
}

ResultadoCompra comprarItem(
  String itemId,
  Personagem personagem,
  Inventario inventario,
) {
  final item = obterItemPorId(itemId);
  if (item == null) {
    return ResultadoCompra(
      sucesso: false,
      erro: 'Item não encontrado',
      personagem: personagem,
      inventario: inventario,
    );
  }

  if (!podeComprar(item, personagem, inventario)) {
    if (personagem.moedas < item.preco && item.moeda == MoedaItem.moedas) {
      return ResultadoCompra(
        sucesso: false,
        erro: 'Moedas insuficientes',
        personagem: personagem,
        inventario: inventario,
      );
    }
    if (personagem.gems < item.preco && item.moeda == MoedaItem.gems) {
      return ResultadoCompra(
        sucesso: false,
        erro: 'Gems insuficientes',
        personagem: personagem,
        inventario: inventario,
      );
    }
    if (jaPossui(itemId, inventario)) {
      return ResultadoCompra(
        sucesso: false,
        erro: 'Você já possui este item',
        personagem: personagem,
        inventario: inventario,
      );
    }
    return ResultadoCompra(
      sucesso: false,
      erro: 'Nível insuficiente',
      personagem: personagem,
      inventario: inventario,
    );
  }

  final novoPersonagem = item.moeda == MoedaItem.moedas
      ? personagem.copyWith(moedas: personagem.moedas - item.preco)
      : personagem.copyWith(gems: personagem.gems - item.preco);

  final novoItem = ItemComprado(
    itemId: itemId,
    dataCompra: DateTime.now().toIso8601String(),
  );

  final novoInventario = Inventario(
    itensComprados: [...inventario.itensComprados, novoItem],
  );

  return ResultadoCompra(
    sucesso: true,
    personagem: novoPersonagem,
    inventario: novoInventario,
  );
}

List<PowerUpAtivo> ativarPowerUp(String itemId, List<PowerUpAtivo> powerupsAtivos) {
  final item = obterItemPorId(itemId);
  if (item?.efeito == null) return powerupsAtivos;

  final agora = DateTime.now();
  final powerup = PowerUpAtivo(
    itemId: itemId,
    tipo: item!.efeito!.tipo,
    ativoEm: agora.toIso8601String(),
    expiraEm: item.efeito!.duracaoMs != null
        ? agora.add(Duration(milliseconds: item.efeito!.duracaoMs!)).toIso8601String()
        : null,
  );

  return [...powerupsAtivos, powerup];
}

List<PowerUpAtivo> limparPowerUpsExpirados(List<PowerUpAtivo> powerupsAtivos) {
  final agora = DateTime.now();
  return powerupsAtivos.where((p) {
    if (p.expiraEm == null) return true;
    return DateTime.parse(p.expiraEm!).isAfter(agora);
  }).toList();
}

bool temPowerUpAtivo(String tipo, List<PowerUpAtivo> powerupsAtivos) {
  final ativos = limparPowerUpsExpirados(powerupsAtivos);
  return ativos.any((p) => p.tipo == tipo);
}

double obterBonusPowerUp(String fonte, List<PowerUpAtivo> powerupsAtivos) {
  final ativos = limparPowerUpsExpirados(powerupsAtivos);

  if (fonte == 'treino' && ativos.any((p) => p.tipo == 'dobro_pe')) return 1.0;
  if (fonte == 'forca' && ativos.any((p) => p.tipo == 'peso_magico')) return 0.2;
  if (fonte == 'cardio' && ativos.any((p) => p.tipo == 'tenis_velocidade')) return 0.2;
  if (fonte == 'xp' && ativos.any((p) => p.tipo == 'pedra_heroi')) return 1.0;

  return 0;
}

List<PowerUpAtivo> removerPowerUpUsado(String itemId, List<PowerUpAtivo> powerupsAtivos) {
  final idx = powerupsAtivos.indexWhere((p) => p.itemId == itemId);
  if (idx == -1) return powerupsAtivos;
  final copia = [...powerupsAtivos];
  copia.removeAt(idx);
  return copia;
}
