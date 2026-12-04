---
slug: placas-solares-viento-simulador-sombras
title: "Por qué desarrollé un simulador de sombras de paneles solares"
summary: "El viento movía mis placas solares y nadie me daba datos para recolocarlas. Así nació un simulador de sombras que funciona en el navegador."
date: 2026-06-16
lastmod: 2026-12-05
draft: false
tags:
  - Desarrollo de software
  - React
  - Three.js
---

Hay noches de viento en las que me cuesta dormir, y la culpa es de los paneles solares que tengo en la terraza. Quería colocarlos de otra forma, pero nadie sabía decirme con datos cuánta producción perdería por las sombras. Así que desarrollé un [simulador de sombras de paneles solares]({{< ref "projects/solar-panel-shadow-simulator" >}}) para averiguarlo.

## Nueve paneles y mucho viento

Vivo en una casa adosada con una terraza superior plana y transitable. Hace unos tres años cambiamos la caldera de gas por aerotermia y construimos una piscina. Con todo el consumo de la casa en la factura de la luz, poner paneles solares salía a cuenta y se podía amortizar en un tiempo razonable.

La instalación tenía nueve paneles de 2x1 metros y 415 Wp (unos 3,7 kWp en total) y un inversor Huawei SUN2000. Los montaron en tres filas de tres, pegados entre sí, como un único panel enorme. Miraba al sur, con 20° de inclinación, sobre una estructura que lo elevaba 70 u 80 cm, la altura del murete que rodea la terraza.

Nada estaba atornillado al suelo: la estructura se sujetaba con lastre. Fue petición mía. Habíamos tenido humedades, arreglarlas nos costó bastante dinero y no quería ni un agujero nuevo en la terraza.

Parecía todo perfecto, hasta que llegaron los días de viento. Donde vivo hay rachas fuertes muchos días al año, y no fui consciente de ello hasta que tuve los paneles ahí arriba. El viento movió la estructura, que dejó de apoyar bien y de repartir el peso como debía. Reforcé la sujeción y la recoloqué como pude, pero devolverla a su sitio era imposible y el resultado no me convencía. La empresa instaladora había dejado de responder.

Aquello me generaba mucha ansiedad. Tras varios años así, pedí presupuesto para colocar los paneles de otra forma. Estaba dispuesto a perder producción a cambio de tranquilidad y seguridad.

## Muchas opiniones y ningún dato

Vinieron varios instaladores, y uno de ellos me hizo varias propuestas, alguna interesante. El problema era saber cómo afectaría el cambio a la producción. Las respuestas eran del tipo "yo creo que..." o "vas a perder mucho".

Me hicieron dudar. Si las sombras iban a dejar la producción a cero, no tenía sentido gastarse el dinero en recolocar los paneles. Para eso, mejor quitarlos.

Necesitaba comparar la instalación que tenía con las nuevas propuestas, con un mínimo de precisión. Lo complicado era tener en cuenta todas las sombras posibles, y ahí empezó el proyecto.

## Lo que le pedía a la herramienta

- **Que me ayudara a decidir con números.** Parece obvio, pero era el objetivo principal. Lo demás era secundario
- **Que costara cero euros.** Tenía que ser fiable y estar siempre disponible, pero sin contratar un servidor ni pagar cada mes. Por eso no quería backend: es complicado tener uno funcionando las 24 horas gratis. Todo debía ejecutarse en el navegador
- **Que respetara la privacidad.** Para un cálculo preciso hacen falta las coordenadas de la casa, que son un dato sensible. No quería guardarlas en una base de datos ni enviarlas a un servidor cualquiera. Solo las recibe Open-Meteo, el servicio de datos meteorológicos, y es opcional: con la estimación geométrica no se envían
- **Que le sirviera a más gente.** A particulares en una situación parecida a la mía, o a profesionales que quisieran justificar sus propuestas con datos y no con opiniones. Incluso fantaseé con sacarle rédito y llegar a un acuerdo con algún instalador, aunque soy consciente de que mi caso es muy particular

Ya había publicado así [EnergyDatum]({{< ref "projects/energydatum" >}}), otra herramienta web desplegada en GitHub Pages. Funcionaba muy bien, pero el desarrollo fue enrevesado, muy de "yo me lo guiso, yo me lo como": no usé ningún framework de frontend, así que tuve que definir yo toda la estructura, con JavaScript, jQuery y Plotly para los gráficos interactivos. Esta vez preferí un framework: React. Lo mío es el backend con Java y Spring, pero con ayuda de la IA me veía capaz.

## El resultado

La aplicación cumple todo lo que me había propuesto. Es una web estática en GitHub Pages, sin backend, y permite:

- Definir la forma de la terraza, los muretes, las barandillas y la posición de los paneles
- Ver la instalación y sus sombras en 3D, con la producción estimada en un momento concreto
- Mostrar los puntos que se comprueban en cada panel y cuáles están en sombra. Así se puede entender por qué la estimación anual da algo raro en un día o un mes
- Comparar varias disposiciones de paneles
- Estimar la producción con la meteorología de años anteriores
- Tener en cuenta los optimizadores, que permiten a cada panel trabajar a su ritmo aunque otros estén en sombra
- Exportar informes en PDF y guardar copias de seguridad de la configuración

También reparte los cálculos entre los hilos disponibles del procesador para tardar menos. Tanto el funcionamiento como la configuración están documentados, y en la [página del proyecto]({{< ref "projects/solar-panel-shadow-simulator" >}}) tienes los enlaces para probarla.

## ¿Compensa el cambio?

La disposición nueva usa los mismos paneles, pero en tres filas separadas, más cerca del suelo, con 9° de inclinación y con optimizadores. Según el simulador, produciría más o menos lo mismo que la instalación actual, o incluso un poco más.

Estos son los números, con la meteorología de 2025:

| Disposición | Producción anual |
|---|---|
| Actual, producción real | 5,55 MWh |
| Actual, según el simulador | 5,52 MWh |
| Nueva, según el simulador | 5,60 MWh |

La estimación se acerca mucho a la producción real, pero no conviene fiarse demasiado, porque depende de las medidas. Si en la configuración pongo los paneles actuales 10 cm más altos, sube un 4 %. En un próximo post explicaré el cálculo con más detalle y con números.

Yo estaba dispuesto a perder producción y resulta que puedo quedarme más o menos igual. Con ese resultado, hemos decidido hacer el cambio. Eso sí, esperaremos a que pase el verano.

## Lo que he aprendido

### Sobre estimar la producción

Es muy complejo, porque influyen muchas variables: la posición exacta de los paneles, los muros, las alturas, las inclinaciones... Y también los ajustes del propio cálculo, como cuántos puntos se comprueban en cada zona del panel y cuántos tienen que estar en sombra para darla por perdida.

### Técnicos

- **Cómo produce una instalación.** Ahora entiendo mejor los diodos que dividen cada panel en zonas, los *strings* (paneles conectados en serie al inversor) y los optimizadores
- **Cómo se calculan las sombras.** Se lanzan rayos desde los paneles hacia el sol para ver si algo los tapa (*ray casting*), y una estructura de datos llamada BVH acelera la búsqueda
- **Documentar, documentar, documentar.** Desde el principio tuve claro que había que documentar los conceptos y el desarrollo, tanto a nivel técnico como funcional
- **No tener backend también limita.** Un navegador solo permite que una web lea datos de otro dominio si ese dominio lo autoriza (CORS). Yo quería usar PVGIS, que estima la producción de un año típico a partir de años pasados y sirve para hacerse una idea de los próximos, pero no admite llamadas desde el navegador. Al final usé la API histórica de Open-Meteo, que sí las admite, aunque solo tiene datos de fechas pasadas

## Desarrollar con IA sin ser de frontend

No usé el modo agente: copiaba y pegaba el código. Así era algo más consciente de lo que hacía y a veces detectaba partes que se podían simplificar. Pero cuando el proyecto creció, sentí que perdía el control. No conozco React, así que tuve que fiarme de las tecnologías, la arquitectura y los patrones que proponía la IA. Tampoco estaba familiarizado con Three.js ni con las fórmulas de ángulos y proyecciones, y por eso intenté documentar lo esencial.

Lo más desesperante eran los errores que la IA no conseguía arreglar. Su explicación era convincente, pero el problema seguía ahí. Con el modo agente habría sido más fácil. Además, no tenía plan de pago: agoté los tokens muchas veces y me tocaba esperar para continuar.

## Actualización: noviembre de 2026

Ya está hecho el cambio. Ahora hay tres filas separadas de tres paneles, todos con optimizador y con 9° de inclinación, sobre bases de hormigón Sunballast que hacen de lastre, también sin fijación al suelo. La parte baja de los paneles queda a poco más de medio metro del suelo, y la alta solo sobresale unos 5 o 10 cm por encima del murete.

![Tres filas de paneles solares casi planos sobre bases de hormigón en una terraza](new-installation.jpg)

Cuando retomé las conversaciones después del verano, decidí añadir también una batería y el modo isla, que permite que la instalación siga funcionando cuando se va la luz. En el gran apagón en España, se fue la luz y fue como si no tuviera paneles.

Cambiar el inversor fue una decisión colateral. Las baterías de Huawei eran demasiado caras, y salía mejor económicamente poner un inversor y una batería DEYE. Además, no es una solución cerrada como la de Huawei: admite baterías de otras marcas. Por otro lado, la integración de Huawei con Home Assistant no permitía una privacidad total, y la del DEYE sí.

Y lo más importante: el problema del viento está resuelto. Ahora toca esperar un año para ver cuán precisas eran las estimaciones de producción.

## Corrección: diciembre de 2026

La primera versión de este post decía que el simulador estimaba 4,5 MWh para la instalación antigua, y yo achacaba la diferencia con la producción real a las medidas. En realidad, el simulador tenía un error: suponía que, sin optimizadores, el panel con más sombra limitaba a todos los de su *string*. Los diodos permiten saltarse la parte en sombra, así que el resto sigue produciendo casi con normalidad.

Ya está corregido, y las cifras de este post son las nuevas. La conclusión no cambia: la disposición nueva produciría más o menos lo mismo que la antigua.
