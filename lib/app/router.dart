import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/features/auth/login_screen.dart';
import 'package:treino_mais/features/auth/register_screen.dart';
import 'package:treino_mais/features/home/home_screen.dart';
import 'package:treino_mais/features/treinos/treinos_screen.dart';
import 'package:treino_mais/features/treinos/criar_treino_screen.dart';
import 'package:treino_mais/features/treinos/selecionar_exercicio_screen.dart';
import 'package:treino_mais/features/treinos/executar_treino_screen.dart';
import 'package:treino_mais/features/treinos/resumo_treino_screen.dart';
import 'package:treino_mais/features/treinos/treino_detalhe_screen.dart';
import 'package:treino_mais/features/treinos/historico_screen.dart';
import 'package:treino_mais/features/exercicios/exercicios_screen.dart';
import 'package:treino_mais/features/exercicios/exercicio_detalhe_screen.dart';
import 'package:treino_mais/features/exercicios/criar_exercicio_screen.dart';
import 'package:treino_mais/features/agua/agua_screen.dart';
import 'package:treino_mais/features/agua/agua_config_screen.dart';
import 'package:treino_mais/features/agua/agua_historico_screen.dart';
import 'package:treino_mais/features/cardio/cardio_screen.dart';
import 'package:treino_mais/features/cardio/adicionar_cardio_screen.dart';
import 'package:treino_mais/features/medidas/medidas_screen.dart';
import 'package:treino_mais/features/perfil/perfil_screen.dart';
import 'package:treino_mais/features/gamification/missoes_screen.dart';
import 'package:treino_mais/features/gamification/batalha_screen.dart';
import 'package:treino_mais/features/loja/loja_screen.dart';
import 'package:treino_mais/features/home/mapa_screen.dart';
import 'package:treino_mais/features/home/compartilhar_screen.dart';
import 'package:treino_mais/features/treinos/iniciar_treino_screen.dart';
import 'package:treino_mais/features/treinos/concluidos_screen.dart';
import 'package:treino_mais/features/configuracoes/configuracoes_screen.dart';
import 'package:treino_mais/features/gamification/progressao_screen.dart';
import 'package:treino_mais/features/treinos/treino_predefinido_screen.dart';
import 'package:treino_mais/features/treinos/graficos_screen.dart';
import 'package:treino_mais/providers/auth_provider.dart';

final rootNavObserver = RouteObserver<ModalRoute>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/';
      return null;
    },
    observers: [rootNavObserver],
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: '/',
        builder: (_, _) => const HomeScreen(),
      ),
      GoRoute(
        path: '/treinos',
        builder: (_, _) => const TreinosScreen(),
      ),
      GoRoute(
        path: '/criar-treino',
        builder: (context, state) {
          final id = state.uri.queryParameters['id'];
          return CriarTreinoScreen(editId: id);
        },
      ),
      GoRoute(
        path: '/selecionar-exercicio',
        builder: (_, _) => const SelecionarExercicioScreen(),
      ),
      GoRoute(
        path: '/executar-treino/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ExecutarTreinoScreen(treinoId: id);
        },
      ),
      GoRoute(
        path: '/resumo-treino',
        builder: (_, _) => const ResumoTreinoScreen(),
      ),
      GoRoute(
        path: '/treino/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return TreinoDetalheScreen(treinoId: id);
        },
      ),
      GoRoute(
        path: '/historico',
        builder: (_, _) => const HistoricoScreen(),
      ),
      GoRoute(
        path: '/exercicios',
        builder: (_, _) => const ExerciciosScreen(),
      ),
      GoRoute(
        path: '/exercicios/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ExercicioDetalheScreen(exercicioId: id);
        },
      ),
      GoRoute(
        path: '/criar-exercicio',
        builder: (_, _) => const CriarExercicioScreen(),
      ),
      GoRoute(
        path: '/editar-exercicio/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return CriarExercicioScreen(editId: id);
        },
      ),
      GoRoute(path: '/agua', builder: (_, _) => const AguaScreen()),
      GoRoute(path: '/agua-config', builder: (_, _) => const AguaConfigScreen()),
      GoRoute(path: '/agua-historico', builder: (_, _) => const AguaHistoricoScreen()),
      GoRoute(path: '/cardio', builder: (_, _) => const CardioScreen()),
      GoRoute(path: '/adicionar-cardio', builder: (_, _) => const AdicionarCardioScreen()),
      GoRoute(path: '/medidas', builder: (_, _) => const MedidasScreen()),
      GoRoute(path: '/perfil', builder: (_, _) => const PerfilScreen()),
      GoRoute(path: '/missoes', builder: (_, _) => const MissoesScreen()),
      GoRoute(path: '/batalha', builder: (_, _) => const BatalhaScreen()),
      GoRoute(path: '/loja', builder: (_, _) => const LojaScreen()),
      GoRoute(path: '/mapa', builder: (_, _) => const MapaScreen()),
      GoRoute(path: '/compartilhar', builder: (_, _) => const CompartilharScreen()),
      GoRoute(path: '/iniciar-treino', builder: (_, _) => const IniciarTreinoScreen()),
      GoRoute(path: '/concluidos', builder: (_, _) => const ConcluidosScreen()),
      GoRoute(path: '/configuracoes', builder: (_, _) => const ConfiguracoesScreen()),
      GoRoute(path: '/progressao', builder: (_, _) => const ProgressaoScreen()),
      GoRoute(
        path: '/treino-predefinido/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return TreinoPreDefinidoScreen(treinoId: id);
        },
      ),
      GoRoute(path: '/graficos', builder: (_, _) => const GraficosScreen()),
    ],
  );
});

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.fundo,
        selectedIndex: 0,
        onDestinationSelected: (i) {},
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Treinos'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Histórico'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
