/* Opération Big Ben — client Vue 3 + Leaflet */
const { createApp, markRaw } = Vue;
const DUREE_MAX = 500;

const app = createApp({
  data() {
    return {
      inventaire: [],      // objets récupérés (réactif => l'UI se met à jour seule)
      selection: null,     // id de l'objet sélectionné dans l'inventaire
      message: '',         // petit message d'aide
      modal: 'intro',      // intro | code | lecture | perdu | gagne | null
      cible: null,         // objet en cours d'interaction (modale)
      saisie: '', erreurCode: false,
      temps: DUREE_MAX, erreurs: 0, mauvaisFils: 0, triche: false,
      pseudo: PSEUDO, scoreFinal: null,
    };
  },
  // created : on prépare les structures NON réactives (Leaflet n'aime pas les Proxy Vue)
  created() {
    this.markers = {};   // id -> { data, marker }
    this.map = null; this.heat = null; this.timer = null; this.trichePasse = false;
  },
  // mounted : le DOM existe, on peut créer la carte Leaflet dans l'app Vue
  async mounted() {
    this.map = markRaw(L.map('map', {
      minZoom: 2,
      maxBounds: [[-85, -180], [85, 180]],
      maxBoundsViscosity: 1.0,   // empêche de sortir du monde car un objet n'est que sur un monde
      zoomSnap: 1,
      wheelPxPerZoomLevel: 120
    }).setView([20, 20], 2));

    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap',
      noWrap: true
    }).addTo(this.map);    
    // Couche WMS heatmap (GeoServer) : créée mais ajoutée uniquement si on "triche"
    this.heat = markRaw(L.tileLayer.wms('http://localhost:8080/geoserver/escape/wms', {
      layers: 'escape:objet', format: 'image/png', transparent: true }));
    this.map.on('zoomend', this.majVisibilite);
    // Chargement des objets de départ
    const objets = await (await fetch('/api/objets')).json();
    objets.forEach(this.ajouterObjet);
    this.map.on('zoomend moveend', this.majVisibilite);
  },
  methods: {
    demarrer() { 
      this.modal = null;
      this.timer = setInterval(() => {
        this.temps--;
        if (this.temps <= 0) this.tempsEcoule();
      }, 1000); 
    },

    dureeJeu() { return DUREE_MAX - this.temps; },
    
    format(s) { return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0'); },

    tempsEcoule() {
      if (this.modal === 'gagne' || this.modal === 'perdu') return;
      clearInterval(this.timer);
      this.temps = 0;
      this.modal = 'temps';
    },

    toggleHeatmap() { 
      this.triche ? this.heat.addTo(this.map) : this.map.removeLayer(this.heat); 
    },
    dire(txt) { 
      this.message = txt; 
    },

    // Crée le marqueur d'un objet (position, icône, clic)
    ajouterObjet(o) {
      const [w, h] = o.icone.taille;
      const marker = L.marker([o.position.lat, o.position.lng], {
        icon: L.icon({ iconUrl: o.icone.url, iconSize: o.icone.taille, iconAnchor: o.icone.ancre }),
        title: o.nom });
      marker.on('click', () => this.clic(o.id));
      this.markers[o.id] = { data: o, marker };
      this.majVisibilite();
    },

    majVisibilite() {
      const z = this.map.getZoom();
      for (const { data, marker } of Object.values(this.markers)) {
        const visible = z >= data.min_zoom;
        const present = this.map.hasLayer(marker);
        if (visible && !present) marker.addTo(this.map);
        if (!visible && present) this.map.removeLayer(marker);
      }
    },

    retirer(id) { const m = this.markers[id]; if (m) { this.map.removeLayer(m.marker); delete this.markers[id]; } },

    // Action au clic, selon le type de l'objet
    async clic(id) {
      const o = this.markers[id].data;
      this.message = '';
      if (o.type === 'recuperable') {            // -> inventaire, disparaît de la carte
        this.inventaire.push(o); this.retirer(id);
        this.dire(`${o.nom} ajouté à l'inventaire.`);
      } else if (o.type === 'code') {            // affiche le code
        this.cible = o; this.modal = 'lecture';
      } else if (o.type === 'bloque_objet') {
        if (this.selection === null) { await this.indice(id); return; }
        const r = await this.debloquer(id, this.selection);
        if (r.ok) this.liberer(id, r.objets);
        else await this.indice(id);              // mauvais objet => indice
      } else if (o.type === 'bloque_code') {
        this.cible = await (await fetch(`/api/objets/${id}`)).json();   // indice via API
        this.saisie = ''; this.erreurCode = false; this.modal = 'code';
      } else if (o.type === 'final') {           // coupe le fil
        const r = await this.debloquer(id, null);
        if (r.piege) {                           // mauvais fil : -100 points, le fil disparaît, la partie continue
          this.mauvaisFils++;
          this.retirer(id);
          this.dire('Mauvais fil ! -100 points. Il reste encore du temps...');
        } else {                                 // bon fil : victoire
          clearInterval(this.timer);
          this.modal = 'gagne';
        }
      }
    },
    // Récupère indice + objet bloquant depuis l'API
    async indice(id) {
      const o = await (await fetch(`/api/objets/${id}`)).json();
      this.dire(`${o.indice} (Objet requis : ${o.nom_bloque})`);
    },
    // Validation côté serveur
    async debloquer(id, valeur) {
      const r = await fetch(`/api/objets/${id}/debloquer`, { method: 'POST',
        headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ valeur }) });
      return r.json();
    },
    async validerCode() {
      const r = await this.debloquer(this.cible.id, this.saisie);
      if (r.ok) { this.modal = null; this.liberer(this.cible.id, r.objets); }
      else { this.erreurCode = true; this.erreurs++; }
    },
    // L'objet débloqué disparaît, les objets libérés apparaissent (déjà fournis par l'API de validation)
    liberer(id, objets) {
      const pos = this.markers[id].data.position;
      this.retirer(id);
      if (this.selection !== null) {          // l'objet utilisé est consommé
        this.inventaire = this.inventaire.filter(i => i.id !== this.selection); this.selection = null;
      }
      objets.forEach(this.ajouterObjet);
      const p = objets[0]?.position || pos;
      this.map.flyTo([p.lat, p.lng], Math.max(...objets.map(o => o.min_zoom), 8));
      this.dire('Débloqué ! Quelque chose est apparu sur la carte…');
    },
    async envoyerScore() {
      if (!this.pseudo.trim()) return;
      const r = await fetch('/api/scores', { method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ pseudo: this.pseudo, duree: this.dureeJeu(), mauvais_fils: this.mauvaisFils, triche: this.trichePasse }) });
      this.scoreFinal = (await r.json()).score;
    },
  },
  watch: { triche(v) { if (v) this.trichePasse = true; } },   // une fois activée, la triche reste comptée
});
window.vm = app.mount('#app');
