-- F3-01 · Catálogos de referencia (RF20).
-- Áreas y saberes: Reglas de operación y aplicación del programa de formación docente,
-- La Gaceta de la Universidad de Guadalajara, 11 de febrero de 2026, «Perfil docente».
-- https://cgai.udg.mx/sites/default/files/adjuntos/pades-gaceta.pdf
-- Tipos de acción: Modelo Institucional para el Desarrollo Profesional Docente (CGAI),
-- «Tipos de acciones formativas»; las descripciones son un resumen.
-- https://cgai.udg.mx/sites/default/files/2026-07/modelo_desarrollo_profesional_docente_udg-cgai.pdf

insert into public.area (id, nombre, es_disciplinar) values
  (1, 'Pedagógica-didáctica', false),
  (2, 'Disciplinar y de investigación', true),
  (3, 'Cultura digital', false),
  (4, 'Bienestar socioemocional', false),
  (5, 'Internacionalización', false),
  (6, 'Compromiso y relevancia social', false);

insert into public.saber (area_id, inciso, descripcion) values
  (1, 'a', 'Diseñar ambientes de aprendizaje y secuencias didácticas con base en metodologías activas y colaborativas, orientadas a la enseñanza de la disciplina, la resolución de problemas, la transferencia del conocimiento y el ejercicio del pensamiento crítico y creativo.'),
  (1, 'b', 'Evalúa el logro de los aprendizajes mediante instrumentos y criterios basados en competencias, integrando procesos de autoevaluación, coevaluación y retroalimentación formativa.'),
  (1, 'c', 'Adapta intervenciones pedagógicas fundamentadas a diferentes modalidades educativas, incluyendo entornos híbridos y presenciales.'),
  (1, 'd', 'Analiza y ajusta su práctica docente a partir de evidencias de aprendizaje, resultados de evaluación y reflexión pedagógica sistemática.'),
  (2, 'a', 'Actualiza permanentemente sus conocimientos en el campo disciplinar en el que se desempeña, incorporando avances y tendencias contemporáneas.'),
  (2, 'b', 'Integra metodologías de investigación educativa y científica en el diseño de estrategias didácticas y procesos de evaluación.'),
  (2, 'c', 'Desarrolla proyectos de investigación, intervención o innovación con participación de estudiantes y vinculación con problemáticas reales del entorno.'),
  (3, 'a', 'Gestiona información digital de manera crítica y ética, mediante el acceso, evaluación, uso y organización de fuentes digitales, integrando principios de literacidad digital.'),
  (3, 'b', 'Produce y selecciona recursos educativos digitales fundamentados pedagógicamente, asegurando un uso ético, responsable y accesible de las tecnologías de la información.'),
  (3, 'c', 'Integra tecnologías emergentes (inteligencia artificial, realidad aumentada/virtual, análisis de datos, entre otras) de forma pertinente en los procesos formativos y contextos disciplinares.'),
  (3, 'd', 'Ejerce una ciudadanía digital responsable, aplicando prácticas de ciberseguridad, protección de datos y uso ético de plataformas y herramientas digitales.'),
  (3, 'e', 'Diseña estrategias educativas con enfoque sociocrítico, que integren tecnologías digitales para atender contextos diversos y promover la inclusión.'),
  (4, 'a', 'Implementa estrategias de acompañamiento y orientación académica que fortalezcan la resiliencia, motivación y bienestar integral del estudiantado.'),
  (4, 'b', 'Canaliza necesidades socioemocionales del estudiantado conforme a los protocolos y recursos institucionales.'),
  (4, 'c', 'Adopta prácticas de autocuidado, resiliencia, motivación y regulación emocional en su desempeño profesional y en la interacción educativa.'),
  (5, 'a', 'Integra perspectivas globales e interculturales en los procesos educativos, promoviendo el reconocimiento de la diversidad cultural y el diálogo entre contextos académicos.'),
  (5, 'b', 'Utiliza lenguas extranjeras en contextos académicos, docentes y de colaboración internacional.'),
  (5, 'c', 'Fomenta la movilidad académica y la cooperación interinstitucional entre estudiantes y colegas.'),
  (5, 'd', 'Diseña e implementa experiencias de aprendizaje con enfoque internacional, mediante estrategias como COIL, clases espejo, co-docencia y proyectos colaborativos con instituciones extranjeras.'),
  (5, 'e', 'Gestiona entornos virtuales interculturales de aprendizaje, facilitando la interacción académica entre estudiantes y docentes de distintos países.'),
  (5, 'f', 'Diseña proyectos educativos con alcance internacional, alineados con prioridades institucionales y problemáticas globales.'),
  (6, 'a', 'Contextualiza su enseñanza considerando el entorno político, económico, social, cultural e histórico local, nacional e internacional.'),
  (6, 'b', 'Integra principios de inclusión, equidad, justicia, interculturalidad, sostenibilidad y derechos humanos en su práctica docente.'),
  (6, 'c', 'Promueve una cultura de paz, mediante la generación de ambientes de aprendizaje seguros, inclusivos y respetuosos que favorecen la participación, la convivencia pacífica y el sentido de pertenencia.'),
  (6, 'd', 'Gestiona proyectos académicos con impacto social, ambiental, cultural o productivo en articulación con actores comunitarios, institucionales y sectoriales.');

insert into public.tipo_accion (id, nombre, descripcion) values
  (1, 'Formación estructurada', 'Acciones secuenciales y programadas, con diseño previo y duración definida: cursos, talleres, diplomados, microcursos y MOOC con curaduría institucional.'),
  (2, 'Colegiada y colaborativa', 'Experiencias colectivas: comunidades de práctica y de aprendizaje, círculos de estudio, redes académicas y seminarios permanentes.'),
  (3, 'Innovación aplicada e investigación sobre la práctica', 'Proyectos e investigaciones que transforman la práctica: laboratorios y proyectos de innovación, investigación-acción, investigación aplicada, hackatones y bootcamps.'),
  (4, 'Vinculación e internacionalización con transferencia', 'Interacción con otros contextos: COIL, clases espejo, codocencia, estancias académicas, redes de cooperación y proyectos interinstitucionales.'),
  (5, 'Acreditación y certificación de saberes', 'Reconocimiento formal de saberes y competencias: certificaciones, microcredenciales, acreditaciones por evidencia y evaluación de portafolio.');
