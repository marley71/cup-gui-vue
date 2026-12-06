import { createRouter, createWebHistory } from '@ionic/vue-router';
import { RouteRecordRaw } from 'vue-router';
import ApplicationLayout from '@/application/layout/ApplicationLayout.vue';
import CorePages from './CorePages';
import SuperAdminPages from './SuperAdminPages';
import DevPages from '@/ionic/router/DevPages';
import cs from 'cupparis-primevue';
import { userApp } from '@/application/stores/userApp';
import { appStatus } from '@/application/stores/appStatus';
import PrimeVuePages from '@/ionic/router/PrimeVuePages';
import applicationRoutes from '@/application/routes';

// let routes: Array<RouteRecordRaw> = [
//   {
//     path: '/',
//     redirect: '/tabs/tab1',
//   },
//   {
//     path: '/tabs',
//     redirect: '/tabs/tab1',
//   },
//   ...CorePages,
// ];
let routes: Array<RouteRecordRaw> = [];
routes = routes.concat(CorePages);
if (import.meta.env.VITE_MODE == 'dev') {
  routes = routes.concat(SuperAdminPages);
}
const devChildren = import.meta.env.VITE_MODE == 'dev' ? (DevPages[0]?.children ?? []) : [];
const primeChildren = parseInt(import.meta.env.VITE_APP_DEV_MENU) ? (PrimeVuePages[0]?.children ?? []) : [];
routes = routes.concat([
  {
      path: '/',
      name: 'application',
      // Un solo ApplicationLayout per tab, manage/* e admin/*.
      // Due parent distinti rimontano ion-menu: dopo la navigazione resta nascosto
      // finché non si ricarica la pagina.
      component : ApplicationLayout,
      children: [
          ...(applicationRoutes[0].children ?? []),
          ...devChildren,
          ...primeChildren,
          {
            path: '/tabs/tab1',
            component: () => import('@/application/pages/Tab1Page.vue'),
          },
          {
            path: '/tabs/tab2',
            component: () => import('@/application/pages/Tab2Page.vue'),
          },
          {
            path: '/tabs/tab3',
            component: () => import('@/application/pages/Tab3Page.vue'),
          },
          {
            path: '/auth/logout',
            name: 'logout',
            component: () => import('@/application/pages/auth/Logout.vue'),
          },
          {
            path: '/auth/profilo',
            name: 'profilo',
            component: () => import('@/application/pages/auth/Profilo.vue'),
          },
          ...SuperAdminPages,
          ...cs.routerConf,
      ],
      meta : {
          requiredAuth : true,
      }
  }
])
console.debug('routes',routes);

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
  scrollBehavior() {
    return { left: 0, top: 0 };
  },
});

router.beforeEach((to, _from, next) => {
  const user = userApp();
  const status = appStatus();

  if (status.error && to.name !== 'error') {
    next({ name: 'error' });
    return;
  }

  if (to.matched.some((record) => record.meta.requiredAuth)) {
    if (!user.isLogged()) {
      next({ name: 'login' });
      return;
    }
  }

  next();
});

cs.CrudCore.event().on('route-error', (event: { msg: string }) => {
  router.push({ name: 'notfound', params: { msg: event.msg } });
});

export default router;
