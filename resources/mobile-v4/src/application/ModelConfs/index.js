/**
* file autogenerato per importare tutti i modelli js necessari all'applicazione vue frontend
* viene generato utilizzando il file models.json per importare tutti i modelli necessari
**/

import cs from 'cupparis-primevue';
import ModelUser from './ModelUser.js';
import ModelUser4 from './ModelUser4.js';
import ModelRoles from './ModelRoles.js';
import ModelQueue from './ModelQueue.js';

export default {
    install(app) {
        cs.CrudVars.modelConfs.ModelUser = ModelUser;
        cs.CrudVars.modelConfs.ModelUser4 = ModelUser4;
        cs.CrudVars.modelConfs.ModelRoles = ModelRoles;
        cs.CrudVars.modelConfs.ModelQueue = ModelQueue;
    }
}

