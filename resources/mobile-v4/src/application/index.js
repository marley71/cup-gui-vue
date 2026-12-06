// import cs from 'cupparis-primevue';
// import ModelConfs from './ModelConfs';
// export default {
//     install(app, callback) {
//         // console.debug('CrudVars',cs.CrudVars)
//         // cs.CrudVars.lang = Object.assign(cs.CrudVars.lang, appLang);
//         // customComponents.install(app);
//         // let viewConfs = this.setDefaultModelConfs(cs.CrudVars.viewConfs);
//         // cs.CrudVars.viewConfs = viewConfs;
//         //throw "errore";
//         ModelConfs.install(app);
//         console.debug('viewConfs', cs.CrudVars.viewConfs);
//         callback();
//     },
//     /**
//      * configurazioni generali delle viste base,record,list, dei modelli
//      * @param modelConfs
//      * @returns {*}
//      */
//     setDefaultModelConfs(modelConfs) {
//         modelConfs = viewsConfs.install(modelConfs);
//         return modelConfs;
//     }
// }


import cs from 'cupparis-primevue';
//import appLang from './assets/it-translations.json';
import models from './config/models.json';
import "./ModelConfs";
import customComponents from "./components";
import viewsConfs from './config/index'
import ModelConfs from './ModelConfs';
import ApplicationLayout from './layout/ApplicationLayout.vue';
import routes from './routes';

//
const translationModules = import.meta.glob('./assets/*-translations.json', { eager: true, import: 'default' });
const lang = import.meta.env.VITE_LANG || 'it';
const appLang = translationModules[`./assets/${lang}-translations.json`] || translationModules['./assets/it-translations.json'];

function registerApplicationRoutes(router) {
    for (const route of routes) {
        if (route.component === ApplicationLayout && Array.isArray(route.children)) {
            for (const child of route.children) {
                router.addRoute('application', child);
            }
            continue;
        }
        router.addRoute(route);
    }
}

export default {
    install(app, callback) {
        console.debug('CrudVars',cs.CrudVars)
        cs.CrudVars.lang = Object.assign(cs.CrudVars.lang, appLang);
        customComponents.install(app);
        let viewConfs = this.setDefaultModelConfs(cs.CrudVars.viewConfs);
        cs.CrudVars.viewConfs = viewConfs;
        ModelConfs.install(app);
        registerApplicationRoutes(app.config.globalProperties.$router);
        //throw "errore";
        callback();
        
    },
    /**
     * configurazioni generali delle viste base,record,list, dei modelli
     * @param modelConfs
     * @returns {*}
     */
    setDefaultModelConfs(modelConfs) {
        modelConfs = viewsConfs.install(modelConfs);
        return modelConfs;
    }
}
