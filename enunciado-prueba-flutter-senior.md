# Prueba Técnica — Desarrollador Flutter Senior
**Fecha:** 16 de abril de 2026  
**Nivel:** Senior  
**Tecnología:** Flutter / Dart  
**Plazo de entrega:** 2 días calendario (~8 horas de desarrollo efectivo)

---

## Contexto del Problema

**MediCitas** es una clínica médica con múltiples especialidades que atiende un promedio de 300 citas diarias. Actualmente, los pacientes agendan sus citas por teléfono o presencialmente, lo que genera problemas frecuentes: doble agendamiento de médicos en el mismo horario, errores en el cálculo de tarifas según especialidad y franja horaria, falta de visibilidad del historial clínico del paciente, y cancelaciones de último minuto sin control ni penalización.

La clínica requiere una **aplicación móvil en Flutter** que permita a los pacientes consultar disponibilidad de médicos, agendar citas con cálculo automático de tarifa, gestionar cancelaciones y reprogramaciones con reglas de penalización, y visualizar su historial de citas. El sistema debe manejar datos locales (puede usar datos en memoria, almacenamiento local o mocks de API REST — la decisión es del candidato).

Se espera una solución robusta, con buena arquitectura, manejo de estado coherente y una experiencia de usuario cuidada, que refleje las capacidades de un desarrollador Flutter senior.

---

## Requerimientos Funcionales

### RF-01: Listado de médicos por especialidad con disponibilidad
La aplicación debe permitir al paciente seleccionar una especialidad médica y visualizar la lista de médicos disponibles para esa especialidad. Para cada médico se debe mostrar: nombre completo, especialidad, valoración (rating de 1 a 5), y los próximos **3 slots horarios disponibles** (considerando las citas ya agendadas). El listado debe permitir **búsqueda por nombre** del médico.

### RF-02: Agendamiento de citas
El paciente puede agendar una cita seleccionando un médico, una fecha y un slot horario disponible. Antes de confirmar, el sistema debe:
- Calcular la **tarifa automáticamente** según las reglas de negocio (RN-01).
- Validar que no existan **conflictos de horario** (RN-03).
- Mostrar una **pantalla de confirmación** con el resumen completo: médico, especialidad, fecha, hora, duración, tarifa calculada (desglosada) y tipo de cita.
- Al confirmar, registrar la cita en estado `AGENDADA`.

### RF-03: Gestión de citas — Cancelación y Reprogramación
- **Cancelación**: El paciente puede cancelar una cita en estado `AGENDADA` o `CONFIRMADA`, sujeto a las reglas de penalización (RN-02). Se debe mostrar la penalización aplicable antes de confirmar la cancelación.
- **Reprogramación**: El paciente puede cambiar la fecha/hora de una cita. Máximo **2 reprogramaciones por cita**. La reprogramación valida conflictos de horario y recalcula la tarifa si cambia la franja horaria. Si la cita ya fue reprogramada 2 veces, no se permite reprogramar nuevamente.
- La transición de estados debe seguir estrictamente las reglas definidas en RN-04.

### RF-04: Historial de citas del paciente
El paciente puede consultar todas sus citas (pasadas y futuras) con los siguientes filtros combinables:
- **Estado**: AGENDADA, CONFIRMADA, COMPLETADA, CANCELADA, NO_ASISTIO
- **Especialidad**
- **Rango de fechas** (desde — hasta)

El listado debe mostrar información resumida y permitir acceder al **detalle completo** de cada cita (médico, horario, tarifa, estado actual, historial de cambios de estado).

---

## Reglas de Negocio

### RN-01: Cálculo de tarifa

La tarifa de una cita se calcula combinando tres factores:

**1. Tarifa base por especialidad** (ver tabla de Datos de Referencia).

**2. Multiplicador por franja horaria:**

| Franja | Horario | Multiplicador |
|--------|---------|---------------|
| TEMPRANA | 6:00 – 8:59 | ×1.20 (+20%) |
| REGULAR | 9:00 – 16:59 | ×1.00 (sin recargo) |
| PREMIUM | 17:00 – 20:00 | ×1.30 (+30%) |

**3. Descuento por cita de seguimiento:**
Si el paciente ya tuvo una cita **COMPLETADA** con el **mismo médico** en los últimos **30 días**, se aplica un descuento del **15%** sobre el subtotal (tarifa base × multiplicador de franja).

**Fórmula:**
```
subtotal = tarifa_base_especialidad × multiplicador_franja
descuento = subtotal × 0.15  (solo si aplica seguimiento)
tarifa_final = subtotal - descuento
```

**Ejemplo**: Cita de Cardiología ($85,000) a las 18:00 (PREMIUM ×1.30), paciente con cita previa con el mismo cardiólogo hace 20 días:
- Subtotal = $85,000 × 1.30 = $110,500
- Descuento seguimiento = $110,500 × 0.15 = $16,575
- **Tarifa final = $93,925**

### RN-02: Reglas de cancelación y penalización

La penalización por cancelación depende del tiempo restante hasta la hora de la cita:

| Tiempo restante | Penalización | Acción |
|-----------------|-------------|--------|
| > 24 horas | Sin penalización ($0) | Cancelación libre |
| 12 – 24 horas | 20% de la tarifa | Se registra cargo de penalización |
| 2 – 12 horas | 50% de la tarifa | Se registra cargo de penalización |
| < 2 horas | **No se permite cancelar** | La app debe bloquear la acción |

**Ejemplo**: Cita con tarifa $93,925 para mañana a las 10:00 AM. Si el paciente cancela hoy a las 3:00 PM (19 horas antes): penalización = $93,925 × 20% = **$18,785**.

### RN-03: Conflictos de horario

- Un **paciente** no puede tener dos citas que se solapen en el tiempo (considerando la duración de cada cita).
- Un **médico** no puede tener dos citas en el mismo slot (considerando la duración).
- La **duración de la cita** varía por especialidad (ver tabla de Datos de Referencia).
- Al validar disponibilidad, se debe considerar un **buffer de 10 minutos** entre citas del mismo médico (tiempo de preparación).

**Ejemplo**: Si un médico tiene una cita de Medicina General (30 min) a las 9:00, su próximo slot disponible es a las 9:40 (30 min de cita + 10 min de buffer).

### RN-04: Transiciones de estado válidas

```
AGENDADA → CONFIRMADA → EN_CURSO → COMPLETADA
AGENDADA → CANCELADA
CONFIRMADA → CANCELADA (con penalización según RN-02)
CONFIRMADA → NO_ASISTIO (si pasan 15 min del horario sin check-in)
```

| Estado actual | Estados destino permitidos |
|---------------|--------------------------|
| AGENDADA | CONFIRMADA, CANCELADA |
| CONFIRMADA | EN_CURSO, CANCELADA, NO_ASISTIO |
| EN_CURSO | COMPLETADA |
| COMPLETADA | *(estado terminal)* |
| CANCELADA | *(estado terminal)* |
| NO_ASISTIO | *(estado terminal)* |

**Nota**: La confirmación (`AGENDADA → CONFIRMADA`) la realiza el paciente manualmente o automáticamente 24 horas antes de la cita. Para esta prueba, implementar al menos la confirmación manual.

---

## Datos de Referencia

### Especialidades, tarifas y duración

| Especialidad | Tarifa Base (COP) | Duración (min) |
|-------------|-------------------|----------------|
| Medicina General | $50,000 | 30 |
| Cardiología | $85,000 | 45 |
| Dermatología | $70,000 | 30 |
| Pediatría | $55,000 | 30 |
| Ortopedia | $80,000 | 45 |
| Neurología | $95,000 | 60 |
| Oftalmología | $65,000 | 30 |
| Ginecología | $75,000 | 45 |

### Médicos de ejemplo

| ID | Nombre | Especialidad | Rating | Max Citas/Día |
|----|--------|-------------|--------|---------------|
| M01 | Dra. Ana López | Cardiología | 4.8 | 12 |
| M02 | Dr. Carlos Ruiz | Medicina General | 4.5 | 16 |
| M03 | Dra. María Torres | Dermatología | 4.9 | 14 |
| M04 | Dr. Jorge Patel | Pediatría | 4.7 | 16 |
| M05 | Dra. Laura Sánchez | Ortopedia | 4.6 | 10 |
| M06 | Dr. Andrés Moreno | Neurología | 4.8 | 8 |
| M07 | Dra. Sofía Herrera | Oftalmología | 4.4 | 14 |
| M08 | Dra. Camila Díaz | Ginecología | 4.7 | 12 |

### Horario de atención
- **Lunes a Viernes**: 6:00 AM – 8:00 PM
- **Sábados**: 7:00 AM – 1:00 PM
- **Domingos y festivos**: No hay atención

---

## Requerimientos Técnicos

- La **arquitectura es de libre elección** del candidato (Clean Architecture, MVVM, MVC, BLoC pattern, etc.). Se evaluará la decisión arquitectónica como indicador de capacidades de diseño.
- El **manejo de estado es de libre elección** (BLoC, Riverpod, Provider, GetX, Signals, etc.). Se evaluará la coherencia y justificación de la elección.
- Se requieren **pruebas automatizadas**: unitarias como mínimo, widget tests y/o integration tests como diferenciador.
- La fuente de datos puede ser **local** (datos en memoria, Hive, SQLite, SharedPreferences, JSON local) o **API mockeada**. La decisión es del candidato.
- La aplicación debe manejar **estados de carga, error y vacío** en la UI.
- La navegación debe ser coherente y funcional.

---

## Entregables Obligatorios

1. **Repositorio GitHub público** con el código fuente completo.
2. **README.md** con:
   - Instrucciones claras para ejecutar el proyecto localmente (`flutter run`).
   - Descripción de la arquitectura elegida y justificación.
   - Solución de manejo de estado elegida y justificación.
   - Tecnologías y paquetes utilizados.
   - Capturas de pantalla o GIF de la app funcionando.
3. **Tests automatizados** que validen los flujos de negocio y reglas principales.
4. El despliegue (APK firmado, web deploy, TestFlight) es **valorado positivamente como bonus**, no obligatorio.

---

## Criterios de Evaluación

Se evaluará:
- Cumplimiento de los requerimientos funcionales y reglas de negocio
- Arquitectura y diseño de la solución
- Manejo de estado: elección, coherencia y correcta implementación
- Calidad del código y principios de diseño aplicados (SOLID, DRY)
- Manejo de errores, estados de carga y casos vacíos
- Cobertura y calidad de las pruebas automatizadas
- UI/UX: diseño visual, usabilidad, responsividad
- Documentación (README, comentarios donde sea necesario)

---

## Notas Adicionales

- Se asume que el candidato puede usar herramientas de IA (Copilot, ChatGPT, etc.). El código funcional es el mínimo esperado; el diferenciador es la calidad estructural, las decisiones de diseño y la comprensión demostrada.
- No es necesario implementar un backend real. Los datos pueden ser locales o mockeados.
- Se valorarán positivamente (no obligatorios): animaciones, temas claro/oscuro, internacionalización, CI/CD configurado, APK generado.
