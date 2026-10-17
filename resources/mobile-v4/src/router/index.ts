import { createRouter, createWebHistory } from '@ionic/vue-router';
import { RouteRecordRaw } from 'vue-router';
import ApplicationLayout from '@/application/layout/ApplicationLayout.vue';
import CorePages from './CorePages';
import SuperAdminPages from './SuperAdminPages';
import cs from 'cupparis-primevue';
import { userApp } from '@/application/stores/userApp';
import { appStatus } from '@/application/stores/appStatus';

let routes: Array<RouteRecordRaw> = [
  {
    path: '/',
    redirect: '/tabs/tab1',
    },
    {
      path: '/logout',
      name: 'logout',
      component: () => import('@/application/pages/auth/Logout.vue'),
    },
  {
    path: '/tabs/',
    component: ApplicationLayout,
    meta: { requiredAuth: true },
    children: [
      {
        path: '',
        redirect: '/tabs/tab1',
      },
      {
        path: 'tab1',
        component: () => import('@/application/pages/Tab1Page.vue'),
      },
      {
        path: 'tab2',
        component: () => import('@/application/pages/Tab2Page.vue'),
      },
      {
        path: 'tab3',
        component: () => import('@/application/pages/Tab3Page.vue'),
      },
      {
        path: 'profilo',
        name: 'profilo',
        component: () => import('@/application/pages/auth/Profilo.vue'),
      },
    ],
  },
  ...CorePages,
  ...SuperAdminPages,
];
routes = routes.concat([
  {
      path: '/',
      //component: SidebarLayout,
      component : ApplicationLayout,
      children: cs.routerConf,    // routes della libreria cupparis le facciamo tutte con utente loggato
      meta : {
          requiredAuth : true,
      }
  }
])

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
