import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'injection_container.dart';

part 'providers.g.dart';

@riverpod
InjectionContainer injectionContainer(InjectionContainerRef ref) {
  return InjectionContainer();
}

@riverpod
SupabaseClient supabaseClient(SupabaseClientRef ref) {
  return ref.watch(injectionContainerProvider).supabaseClient;
}

@riverpod
FlutterSecureStorage secureStorage(SecureStorageRef ref) {
  return ref.watch(injectionContainerProvider).secureStorage;
}

@riverpod
SharedPreferences prefs(PrefsRef ref) {
  return ref.watch(injectionContainerProvider).prefs;
}
