import ApplicationLayout from "@/application/layout/ApplicationLayout.vue";

export default [
    {
        path: '/',
        component: ApplicationLayout,
        children: [
        
            // {
            //     path: '/test2-manage-constraint/:created_by',
            //     name: 'test2-manage-constraint',
            //     component: () => import('@/ionic/pages/help/ManageConstraint.vue')
            // },
            {
                path: '/test2-widgets/:case*',
                name: 'test2-widgets',
                component: () => import('@/ionic/pages/help/TestWidgets.vue')
            },
            {
                path: '/test2-actions',
                name: 'test2-actions',
                component: () => import('@/ionic/pages/help/TestActions.vue')
            },
            {
                path: '/test2-views/:case*',
                name: 'test2-views',
                component: () => import('@/ionic/pages/help/TestViews.vue')
            },
            {
                path: '/test2-manage/:case*',
                name: 'test2-manage',
                component: () => import('@/ionic/pages/help/TestManage.vue')
            },
            {
                path: '/test2-import/:case*',
                name: 'test2-import',
                component: () => import('@/ionic/pages/help/TestImport.vue')
            },
            {
                path: '/test2-esperimenti',
                name: 'test2-esperimenti',
                component: () => import('@/ionic/pages/help/Esperimenti.vue')
            },
            {
                path: '/test2-dialogs',
                name: 'test2-dialogs',
                component: () => import('@/ionic/pages/help/TestDialogs.vue')
            },
            {
                path: '/test2-dt',
                name: 'test2-dt',
                component: () => import('@/ionic/pages/help/DynamicTemplate.vue')
            },
        ],
        meta : {
            requiredAuth : true,
        }
    }
]
