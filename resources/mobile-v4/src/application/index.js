import cs from 'cupparis-primevue';
import ModelConfs from './ModelConfs';
export default {
    install(app, callback) {
        // console.debug('CrudVars',cs.CrudVars)
        // cs.CrudVars.lang = Object.assign(cs.CrudVars.lang, appLang);
        // customComponents.install(app);
        // let viewConfs = this.setDefaultModelConfs(cs.CrudVars.viewConfs);
        // cs.CrudVars.viewConfs = viewConfs;
        //throw "errore";
        ModelConfs.install(app);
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