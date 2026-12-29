// Authorized networks and domains, one per line, with the name that readers see. Single addresses go
// in the D1 table allowed_emails, which is never shown.

// From these networks any address works (IPv4 or IPv6, in CIDR notation). In numerical order.
export const NETWORKS = [
  ["146.83.0.0/16", "REUNA"],
  ["146.155.0.0/16", "Pontificia Universidad Católica de Chile"],
  ["152.74.0.0/16", "Universidad de Concepción"],
  ["158.170.0.0/16", "Universidad de Santiago de Chile"],
  ["158.251.0.0/16", "Pontificia Universidad Católica de Valparaíso"],
];

// Categories in the order in which they are shown; the tests check that DOMAINS follows it.
export const CATEGORIES = {
  "CRUCH-CUECH": "CRUCH · Universidades del Estado (CUECH)",
  "CRUCH-G9": "CRUCH · Red G9",
  "CRUCH": "CRUCH · Otras universidades",
  "Chile": "Otras universidades chilenas",
  "Colombia": "Colombia",
  "México": "México",
  "Uruguay": "Uruguay",
  "Argentina": "Argentina",
};

// Each domain includes its subdomains: ubiobio.cl covers alumnos.ubiobio.cl.
// Chile first, then Colombia, then the other countries from north to south.
// Within each group, universities go from north to south by main campus.
// Each university starts with its main domain (website); domains with the same name
// are shown together.
export const DOMAINS = [
  // CRUCH, state universities (CUECH)
  ["uta.cl", "Universidad de Tarapacá", "CRUCH-CUECH"],
  ["unap.cl", "Universidad Arturo Prat", "CRUCH-CUECH"],
  ["uantof.cl", "Universidad de Antofagasta", "CRUCH-CUECH"],
  ["uda.cl", "Universidad de Atacama", "CRUCH-CUECH"],
  ["userena.cl", "Universidad de La Serena", "CRUCH-CUECH"],
  ["uv.cl", "Universidad de Valparaíso", "CRUCH-CUECH"],
  ["upla.cl", "Universidad de Playa Ancha", "CRUCH-CUECH"],
  ["uchile.cl", "Universidad de Chile", "CRUCH-CUECH"],
  ["usach.cl", "Universidad de Santiago de Chile", "CRUCH-CUECH"],
  ["umce.cl", "Universidad Metropolitana de Ciencias de la Educación", "CRUCH-CUECH"],
  ["utem.cl", "Universidad Tecnológica Metropolitana", "CRUCH-CUECH"],
  ["uoh.cl", "Universidad de O'Higgins", "CRUCH-CUECH"],
  ["utalca.cl", "Universidad de Talca", "CRUCH-CUECH"],
  ["ubiobio.cl", "Universidad del Bío-Bío", "CRUCH-CUECH"],
  ["ufro.cl", "Universidad de La Frontera", "CRUCH-CUECH"],
  ["ufrontera.cl", "Universidad de La Frontera", "CRUCH-CUECH"], // staff mail
  ["ufromail.cl", "Universidad de La Frontera", "CRUCH-CUECH"], // student mail
  ["ulagos.cl", "Universidad de Los Lagos", "CRUCH-CUECH"],
  ["uaysen.cl", "Universidad de Aysén", "CRUCH-CUECH"],
  ["umag.cl", "Universidad de Magallanes", "CRUCH-CUECH"],

  // CRUCH, public non-state universities (G9)
  ["ucn.cl", "Universidad Católica del Norte", "CRUCH-G9"],
  ["usm.cl", "Universidad Técnica Federico Santa María", "CRUCH-G9"],
  ["utfsm.cl", "Universidad Técnica Federico Santa María", "CRUCH-G9"], // former domain
  ["pucv.cl", "Pontificia Universidad Católica de Valparaíso", "CRUCH-G9"],
  ["ucv.cl", "Pontificia Universidad Católica de Valparaíso", "CRUCH-G9"], // former domain
  ["uc.cl", "Pontificia Universidad Católica de Chile", "CRUCH-G9"],
  ["puc.cl", "Pontificia Universidad Católica de Chile", "CRUCH-G9"], // alternate mail
  ["ucm.cl", "Universidad Católica del Maule", "CRUCH-G9"],
  ["udec.cl", "Universidad de Concepción", "CRUCH-G9"],
  ["ucsc.cl", "Universidad Católica de la Santísima Concepción", "CRUCH-G9"],
  ["uct.cl", "Universidad Católica de Temuco", "CRUCH-G9"],
  ["uach.cl", "Universidad Austral de Chile", "CRUCH-G9"],

  // CRUCH, neither CUECH nor G9
  ["udp.cl", "Universidad Diego Portales", "CRUCH"],
  ["uahurtado.cl", "Universidad Alberto Hurtado", "CRUCH"],
  ["uandes.cl", "Universidad de los Andes", "CRUCH"],
  ["miuandes.cl", "Universidad de los Andes", "CRUCH"], // student, staff and alumni mail

  // Chile, outside CRUCH
  ["uai.cl", "Universidad Adolfo Ibáñez", "Chile"],
  ["unab.cl", "Universidad Andrés Bello", "Chile"],
  ["uandresbello.edu", "Universidad Andrés Bello", "Chile"], // institutional mail
  ["uss.cl", "Universidad San Sebastián", "Chile"],
  ["udd.cl", "Universidad del Desarrollo", "Chile"],

  // Colombia
  ["cuc.edu.co", "Universidad de la Costa", "Colombia"],
  ["udea.edu.co", "Universidad de Antioquia", "Colombia"],
  ["uniandes.edu.co", "Universidad de los Andes, Colombia", "Colombia"],
  ["unal.edu.co", "Universidad Nacional de Colombia", "Colombia"],
  ["javeriana.edu.co", "Pontificia Universidad Javeriana", "Colombia"],
  ["javerianacali.edu.co", "Pontificia Universidad Javeriana Cali", "Colombia"],
  ["univalle.edu.co", "Universidad del Valle", "Colombia"],
  ["correounivalle.edu.co", "Universidad del Valle", "Colombia"], // staff and student mail

  // Mexico
  ["tec.mx", "Tecnológico de Monterrey", "México"],
  ["unam.mx", "Universidad Nacional Autónoma de México", "México"],

  // Uruguay
  ["udelar.edu.uy", "Universidad de la República", "Uruguay"],
  ["fing.edu.uy", "Universidad de la República", "Uruguay"], // engineering faculty

  // Argentina
  ["uba.ar", "Universidad de Buenos Aires", "Argentina"],
];
