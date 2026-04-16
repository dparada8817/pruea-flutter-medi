# MediCitas - App de Gestión de Citas Médicas

Aplicación móvil desarrollada en Flutter para la clínica **MediCitas**, que permite a los pacientes consultar disponibilidad de médicos, agendar citas con cálculo automático de tarifa, gestionar cancelaciones y reprogramaciones con reglas de penalización, y visualizar su historial de citas.

## Ejecutar el Proyecto

```bash
# Clonar el repositorio
git clone <repo-url>
cd medi_citas

# Instalar dependencias
flutter pub get

# Ejecutar la app
flutter run

# Ejecutar tests
flutter test

# Análisis estático
flutter analyze
```

**Requisitos:** Flutter SDK >= 3.7.0, Dart >= 3.7.0

---

## Arquitectura

### Clean Architecture con organización por features

```
lib/
├── core/           # Enums, utilidades, tema, widgets compartidos
├── features/
│   ├── doctors/    # Listado y búsqueda de médicos
│   ├── appointments/ # Agendamiento, cancelación, reprogramación
│   └── history/    # Historial de citas
├── navigation/     # GoRouter configuration
├── injection_container.dart  # Inyección de dependencias
├── app.dart        # MaterialApp
└── main.dart       # Entry point
```

Cada feature sigue la estructura de 3 capas:

- **Domain**: Entidades (Dart puro), interfaces de repositorios, casos de uso
- **Data**: Implementaciones de repositorios, datasources en memoria
- **Presentation**: BLoCs, páginas, widgets

### Justificación

Se eligió **Clean Architecture** porque:

1. **Separación de responsabilidades**: La lógica de negocio (cálculo de tarifas, penalizaciones, validación de conflictos) vive en funciones puras sin dependencia de Flutter, lo que las hace trivialmente testeables.
2. **Regla de dependencia**: Las dependencias apuntan hacia adentro. El dominio no conoce ni Flutter, ni BLoC, ni la fuente de datos, facilitando cambios futuros (e.g., migrar a una API REST real).
3. **Testeabilidad**: Cada caso de uso es una clase con una responsabilidad única, fácil de probar de forma aislada con mocks.

---

## Manejo de Estado: BLoC (flutter_bloc)

### Justificación

1. **Modelo evento/estado explícito**: Las transiciones de estado del dominio (AGENDADA → CONFIRMADA → EN_CURSO → COMPLETADA) se mapean directamente al patrón BLoC. Cada acción del usuario es un evento; cada configuración de UI resultante es un estado.
2. **Trazabilidad**: `BlocObserver` permite registrar cada evento y transición de estado.
3. **Testeabilidad**: `blocTest` del paquete `bloc_test` permite verificar que "dado estado X, cuando ocurre evento Y, se emite estado Z".
4. **Separación de la UI**: Los BLoCs no contienen imports de Flutter. La UI reacciona con `BlocBuilder` y `BlocListener`.

### BLoCs implementados (5)

| BLoC | Responsabilidad |
|------|----------------|
| `DoctorListBloc` | Listar médicos por especialidad, búsqueda por nombre |
| `SchedulingBloc` | Flujo multi-paso de agendamiento |
| `CancellationBloc` | Preview de penalización y cancelación |
| `ReschedulingBloc` | Reprogramación con validación |
| `HistoryBloc` | Historial con filtros combinables |

---

## Reglas de Negocio Implementadas

### RN-01: Cálculo de Tarifa
- Tarifa base por especialidad × multiplicador de franja horaria
- Descuento del 15% por seguimiento (cita COMPLETADA con mismo médico en últimos 30 días)
- Implementado en `lib/core/utils/tariff_calculator.dart` como función pura

### RN-02: Penalización por Cancelación
- \> 24h: sin penalización
- 12-24h: 20% de la tarifa
- 2-12h: 50% de la tarifa
- < 2h: cancelación bloqueada
- Implementado en `lib/core/utils/cancellation_calculator.dart`

### RN-03: Conflictos de Horario
- Validación de solapamiento para paciente y médico
- Buffer de 10 minutos entre citas del médico
- Implementado en `lib/core/utils/conflict_validator.dart`

### RN-04: Transiciones de Estado
- Máquina de estados estricta: AGENDADA → CONFIRMADA → EN_CURSO → COMPLETADA
- Confirmación manual del paciente
- Implementado en `lib/core/utils/state_machine.dart`

---

## Tecnologías y Paquetes

| Paquete | Versión | Propósito |
|---------|---------|-----------|
| `flutter_bloc` | ^9.1.0 | Manejo de estado |
| `equatable` | ^2.0.7 | Igualdad por valor |
| `dartz` | ^0.10.1 | `Either<Failure, T>` para manejo funcional de errores |
| `get_it` | ^8.0.3 | Inyección de dependencias (Service Locator) |
| `go_router` | ^14.8.1 | Navegación declarativa |
| `intl` | ^0.20.2 | Formateo de fechas y moneda (COP) |
| `bloc_test` | ^9.1.7 | Testing de BLoCs |
| `mocktail` | ^1.0.4 | Mocking sin generación de código |

---

## Fuente de Datos

Se utiliza un **datasource en memoria** (`AppointmentLocalDatasource`) con datos semilla pre-poblados que demuestran todos los estados y funcionalidades:

- Cita completada (habilita descuento de seguimiento)
- Citas agendadas y confirmadas (para confirmar, cancelar, reprogramar)
- Cita cancelada y no asistió (estados terminales en historial)
- Citas con 1 y 2 reprogramaciones (para demostrar el límite)
- Cita en franja temprana (multiplicador 1.20)

La abstracción mediante repositorios permite migrar a una fuente real sin cambiar dominio ni presentación.

---

## Pantallas

1. **Selección de Especialidad** — Grid de 8 especialidades con tarifa base y duración
2. **Lista de Médicos** — Médicos por especialidad con rating, próximos 3 slots disponibles, búsqueda por nombre
3. **Selección de Horario** — Selector de fecha horizontal + grid de slots color-coded (Temprana/Regular/Premium)
4. **Confirmación** — Resumen completo con desglose de tarifa
5. **Historial** — Todas las citas con filtros por estado y especialidad
6. **Detalle de Cita** — Información completa, desglose de tarifa, timeline de estados, acciones contextuales
7. **Cancelación** — Preview de penalización con confirmación
8. **Reprogramación** — Nueva selección de slot con recálculo de tarifa

---

## Testing

### Tests Unitarios
- `tariff_calculator_test.dart` — 14 casos incluyendo el ejemplo del enunciado ($93,925)
- `cancellation_calculator_test.dart` — 9 casos con todos los rangos de tiempo
- `conflict_validator_test.dart` — 10 casos incluyendo buffer de 10 minutos
- `state_machine_test.dart` — 12 casos cubriendo todas las transiciones
- `date_utils_test.dart` — 8 casos para horarios laborales y generación de slots

### BLoC Tests
- `doctor_list_bloc_test.dart` — Loading, Loaded, Empty, Error, Search
- `scheduling_bloc_test.dart` — Flujo completo de agendamiento
- `cancellation_bloc_test.dart` — Preview, confirmación, bloqueo
- `history_bloc_test.dart` — Carga, filtros, estados vacíos

### Widget Tests
- `doctor_card_test.dart` — Renderizado de información del médico
- `specialty_selection_test.dart` — Las 8 especialidades visibles

```bash
# Ejecutar todos los tests
flutter test

# Ejecutar con cobertura
flutter test --coverage
```

---

## Principios de Diseño Aplicados

- **SOLID**: Cada clase tiene una responsabilidad única. Las dependencias se inyectan, no se crean internamente.
- **DRY**: Las reglas de negocio son funciones puras reutilizadas por múltiples casos de uso.
- **Fail-fast con tipos**: `Either<Failure, T>` fuerza el manejo explícito de errores.
- **Inmutabilidad**: Entidades con `Equatable` y `copyWith`, estados sealed.
- **Separación de concerns**: UI no conoce reglas de negocio; BLoCs no conocen widgets; dominio no conoce Flutter.
