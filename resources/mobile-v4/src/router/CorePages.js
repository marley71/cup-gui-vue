import LoginLayout from "@/application/layout/LoginLayout.vue";
import ErrorLayout from '@/application/layout/ErrorLayout.vue';

export default [
    {
        path: '/auth',
        component: LoginLayout,
        children: [
            {
                path: '',
                redirect: { name: 'login' },
            },
            {
                path: 'login',
                name: 'login',
                component: () => import('@/application/pages/auth/Login.vue')
            },
            {
                path: 'access',
                name: 'accessDenied',
                component: () => import('@/application/pages/auth/Access.vue')
            },
            {
                path: 'error',
                name: 'authError',
                component: () => import('@/application/pages/auth/Error.vue')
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
