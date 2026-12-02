export default [
    {
        path: '/admin/ruoli',
        name: 'ruoli',
        component: () => import('../ionic/pages/superadmin/RuoliPage.vue'),
    },
    {
        path: '/admin/models-confs',
        name: 'model-confs',
        component: () => import('../ionic/pages/superadmin/ModelsConfiguration.vue'),
    },
    {
        path: '/admin/deploy',
        name: 'deploy',
        component: () => import('../ionic/pages/superadmin/DeployPage.vue'),
    },
]
