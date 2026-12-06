import LoginLayout from "@/application/layout/LoginLayout.vue";
import ErrorLayout from '@/application/layout/ErrorLayout.vue';

export default [
    {
        path: '/auth',
        component: LoginLayout,
        children: [
            {
                path: '/auth',
                redirect: { name: 'login' },
            },
            {
                path: '/auth/login',
                name: 'login',
                component: () => import('@/application/pages/auth/Login.vue')
            },
            {
                path: '/auth/access',
                name: 'accessDenied',
                component: () => import('@/application/pages/auth/Access.vue')
            },
            {
                path: '/auth/error',
                name: 'authError',
                component: () => import('@/application/pages/auth/Error.vue')
            },
            {
                path: '/auth/profilo',
                name: 'profilo',
                component: () => import('@/application/pages/auth/Profilo.vue')
            },
        ]
    },
    {
        path: '/error',
        component: ErrorLayout,
        name: 'error',
    },
    {
        path: '/:catchAll(.*)',
        name: 'notfound',
        component: () => import('@/application/pages/NotFound.vue'),
    },
]
