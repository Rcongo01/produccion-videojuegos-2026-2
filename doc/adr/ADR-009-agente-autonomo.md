# Registro de Decisión de Arquitectura (ADR)

## ADR-009: Agente autónomo como componente con interfaz programática de interacción

* **Estado:** Aprobado
* **Fecha:** 2026-11-03
* **Autor:** Ronaldo Congo Cancelado

### Contexto

La Guía 11 pide un ayudante autónomo que perciba el escenario, decida con una FSM y actúe sobre los objetos del juego reutilizando la lógica del jugador. En *Armar mi plato* la única interacción del jugador con un alimento era arrastrarlo; un agente que arrastrara alimentos jugaría por el niño.

### Decisión

* El agente (`PlatitoHelper`) es una **escena independiente** con su FSM, su sensor y su energía; la partida solo lo instancia, lo pausa y lo detiene.
* Se agrega al alimento una interacción nueva y educativa: **revelar la pista** de su grupo en 3 pasos (`handle_click()`), sin cambiar su FSM de 5 estados.
* `handle_click()` no conoce la entrada física. El jugador la llama con la acción `hint` (clic derecho) y los sistemas externos con **`interact_agent()`**.
* Percepción con `RayCast2D` sobre una **capa de física dedicada** ("alimentos"); las reglas viven en `is_valid_target()`.
* El ayudante respeta el ajuste *Pistas* del niño.

### Consecuencias

* **Positivas:** jugador y agente comparten una sola implementación; el agente sirve como base de pruebas de integración (`test_agent_finds_approaches_and_completes_a_hint`); se pueden agregar más agentes o cambiar sus reglas sin tocar el alimento.
* **Negativas / Costos:** el rayo solo detecta el primer objeto en su línea; un alimento detrás de otro se ve hasta que el rayo gira o el agente se mueve. Los valores de energía son de diseño y deben revisarse con niños reales.
