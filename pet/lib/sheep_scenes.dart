/// Stable native sheep scene IDs; 20–22 are reserved for other animals.
const sheepScenes=<int,List<String>>{0:["Riposo","Repos","Rest","Descanso"],1:["Danza e salto","Danse et saut","Dance and jump","Baile y salto"],2:["Staccionata","Clôture","Fence","Valla"],3:["Pascolo","Pâturage","Grazing","Pastoreo"],4:["Pozzanghera","Flaque","Puddle","Charco"],5:["Bere","Boire","Drink","Beber"],6:["Fiore","Fleur","Flower","Flor"],7:["Sorpresa","Surprise","Surprise","Sorpresa"],8:["Bagnetto","Bain","Bath","Baño"],9:["Capriola","Roulade","Roll","Voltereta"],10:["Guarda giù","Regarder en bas","Look down","Mirar abajo"],11:["Corsa","Course","Run","Carrera"],12:["Saltelli","Petits sauts","Bouncing","Saltitos"],13:["Inseguimento lupo","Poursuite du loup","Wolf chase","Persecución del lobo"],14:["Amicizia col lupo","Amitié avec le loup","Wolf friendship","Amistad con el lobo"],15:["Grattatina","Grattage","Scratch","Rascarse"],16:["Starnuto","Éternuement","Sneeze","Estornudo"],17:["Sbadiglio","Bâillement","Yawn","Bostezo"],18:["Sogno","Rêve","Dream","Sueño"],19:["Farfalla","Papillon","Butterfly","Mariposa"],23:["Pallina","Balle","Ball","Pelota"],24:["Nascondino","Cache-cache","Hide and seek","Escondite"],25:["Pulizia","Nettoyage","Wash","Limpieza"],26:["Affetto","Affection","Affection","Cariño"],27:["Festa","Fête","Celebration","Fiesta"],28:["Luna","Lune","Moon","Luna"],29:["Pecora nera","Mouton noir","Black sheep","Oveja negra"],30:["Bisognino","Petit besoin","Toilet break","Necesidades"],31:["Rimbalzo e capriola","Rebond et roulade","Bounce and flip","Rebote y voltereta"],32:["Salto dal bordo","Saut du bord","Edge jump","Salto del borde"],33:["Incontro con un'altra pecora","Rencontre d'un mouton","Meet another sheep","Encuentro con otra oveja"],34:["Rapimento UFO","Enlèvement OVNI","UFO abduction","Abducción OVNI"],35:["Ritorno dallo spazio","Retour de l’espace","Space reentry","Regreso del espacio"]};

bool isSheepScene(int id)=>sheepScenes.containsKey(id);

/// Next scene in catalog order, without wrapping or visiting reserved IDs.
int? nextSheepScene(int current) {
  var found=false;
  for(final id in sheepScenes.keys){
    if(found) return id;
    if(id==current) found=true;
  }
  return null;
}
