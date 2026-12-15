
//Obliger à remplir le champ du nom d'utilisateur
const form = document.getElementById('form_connexion');
const nom_utilisateur = document.getElementById('nom_utilisateur');
const erreur = document.getElementById('message_erreur');

form.addEventListener('submit', function (event) {
    const pseudo = nom_utilisateur.value;

    if (pseudo === '') {
        event.preventDefault();
        erreur.textContent = "Veuillez entrer un nom d'utilisateur";
        erreur.hidden = false;
        nom_utilisateur.focus();
    } else {
        erreur.hidden = true;
    }
});
