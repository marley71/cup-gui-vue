import './style.css'
import { createApp } from 'vue'
import { createPinia } from 'pinia'
import piniaPluginPersistedstate from 'pinia-plugin-persistedstate'
import App from './App.vue'
import PrimeVue from 'primevue/config';
import "@fortawesome/fontawesome-free/css/all.css"
import router from './router';
import application from './application/index.js';
import { IonicVue } from '@ionic/vue';
import cs from "cupparis-primevue";
import {appStatus} from './application/stores/appStatus';
import CrudInit from './ionic/crud/CrudInit';
import themeColors from './application/themeColors';
import 'primeicons/primeicons.css';

/* Core CSS required for Ionic components to work properly */
import '@ionic/vue/css/core.css';

/* Basic CSS for apps built with Ionic */
import '@ionic/vue/css/normalize.css';
import '@ionic/vue/css/structure.css';
import '@ionic/vue/css/typography.css';

/* Optional CSS utils that can be commented out */
import '@ionic/vue/css/padding.css';
import '@ionic/vue/css/float-elements.css';
import '@ionic/vue/css/text-alignment.css';
import '@ionic/vue/css/text-transformation.css';
import '@ionic/vue/css/flex-utils.css';
import '@ionic/vue/css/display.css';

/**
 * Ionic Dark Mode
 * -----------------------------------------------------
 * For more info, please see:
 * https://ionicframework.com/docs/theming/dark-mode
 */

/* @import '@ionic/vue/css/palettes/dark.always.css'; */
/* @import '@ionic/vue/css/palettes/dark.class.css'; */
import '@ionic/vue/css/palettes/dark.system.css';

/* Theme variables */
import './theme/variables.css';

const app = createApp(App);
const pinia = createPinia();
pinia.use(piniaPluginPersistedstate);

app.use(pinia);
app.use(IonicVue)
app.use(router);

console.debug('colors', themeColors.getTheme());
app.use(PrimeVue, {
    ripple: true,
    inputStyle: 'outlined',
    theme: {
        preset: themeColors.getTheme(),
        options : {
          darkModeSelector: '.app-dark'
      },
    }
});
function mountApp(error: boolean) {
  console.debug('mountApp',error);
  app.mount('#app');
  if (error) {
      router.push('/error');
  } else {
      console.debug('Applicazione installata senza errori redirect to /')
      //router.push('/tabs/tab1');
  }
}


//router.isReady().then(() => {
  console.debug('router isReady');
  const appStatusInstance = appStatus();
  appStatusInstance.clear();
  CrudInit.install(app).then(function () {
      cs.install(app);
      if (cs.CrudHelpers.hasDarkMode()) {
          document.documentElement.classList.add('app-dark');
      }
      CrudInit.loadMenu().then(function() {
          try {
              console.debug('installo applicazione ... ')
              application.install(app,function (result: any) {
                  console.debug('result',result);
                  console.debug('modelConfs caricati',cs.CrudVars.modelConfs)
                  mountApp(false);
              })
          } catch (error) {
              console.debug('installo applicazione ...errore ')
              console.error(error);
              appStatusInstance.setError('Caricamento menu applicazione fallito',error);
              mountApp(true);
          }

      }).catch((error: any) => {
          console.error(error);
          console.error('Caricamento menu applicazione fallito',error);
          const appStatusInstance = appStatus();
          appStatusInstance.setError('Caricamento menu applicazione fallito',error.message);
          mountApp(true);
          console.error(error);
      })
  })
//});
