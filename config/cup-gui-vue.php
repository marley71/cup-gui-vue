<?php

return [
    'services' => [
        Marley71\CupGuiVue\WebSockets\SystemService::class, //classi che espletano servizi websocket
        Marley71\CupGuiVue\WebSockets\DbService::class,
        Marley71\CupGuiVue\WebSockets\RolesService::class
    ],
    'cupparis-primevue-git' => 'https://github.com/marley71/cupparis-primevue.git', //'git@github.com:marley71/cupparis-primevue.git',
    'cupparis-primevue-branch' => 'v4',  // branch libreria cupparis-primevue
    //'cupparis_primevue_path' => env('VUEAPP_CUPPARIS_PRIMEVUE',resource_path('cupparis-primevue')), // path dove vogliamo venga installata la cupparis-primevue
    'env' => [
        'local' => [  // crea il file env per vite .env.local
            "VITE_APP_USE_API"=>1,
            "VITE_APP_DYNAMIC_ENV"=>"/data/dynamic-conf.json",
            "VITE_APP_DEV_MENU"=>1,
            "VITE_API_MENU"=>"/api/app-menu",
            "VITE_WEBSOCKET_SERVER"=>"ws://" .  env('VUEAPP_DOMAIN','localhost') . ':' . env('VUEAPP_WEBSOCKET_PORT',7071),
            "VITE_WEB_SOCKET_SERVICES"=>"system,db,roles",   // servizi da utilizzare un sottoinsieme dei services definiti sopra
            "VITE_MODE"=> "dev",
            "VITE_RESOURCES_PATH" => base_path(env('VUEAPP_APPLICATION_PATH','resources/vue-application-v4')), // path dove ci saranno le risorse dell'applicazione
            "VITE_APP_TARGET" => env('APP_URL','localhost'),
            "APP_DOMAIN" => env('VUEAPP_DOMAIN'),
            "APP_TARGET"=> env('APP_URL','localhost'),
            "APP_HOST"=> env('VUEAPP_HOST','0.0.0.0'), // url in ascolto del server npm vite
            "APP_PORT"=> env('VUEAPP_PORT','8001'),  // porta in ascolto del server npm vite
            "APP_RESOURCES_PATH" => base_path(env('VUEAPP_APPLICATION_PATH','resources/vue-application-v4')), // path dove ci saranno le risorse dell'applicazione
            "APP_CUPPARIS_PRIMEVUE" => base_path(env('VUEAPP_FOLDER','resources'))  . '/cupparis-primevue', // path dove si trova la libreria cupparis-primevue
            "APP_CERT_PATH" => env('VUEAPP_CERT_FOLDER',null),  // path dove si trovano i certificati per il websocket secure i nomi che cercherà vite sono key.pem e cert.pem
            "VITE_PUBLISH_DIR" => '/@fs/' . base_path(env('VUEAPP_APPLICATION_PATH','resources/vue-application-v4') . '/src/application/assets/html-template/'),
            "VITE_HELP_DIR" => '/@fs/' . base_path(env('VUEAPP_APPLICATION_PATH','resources/vue-application-v4'))  . '/cupparis-primevue/',
            "VITE_RETURN_URL_LOGIN" => '/dashboard',
            "VITE_VERSION" => env('VUEAPP_VERSION','1.0.0'),

        ],
        'production' => [ // crea il file env per vite .env.production
            "VITE_APP_USE_API"=>1,
            "VITE_APP_DINAMIC_CONF"=>"/data/dynamic-conf.json",
            "VITE_APP_DYNAMIC_ENV"=>"/data/dynamic-conf.json",
            "VITE_API_MENU"=>"/api/app-menu",
            "VITE_MODE"=>"prod",
            "VITE_APP_DEV_MENU"=>0,
            "VITE_RESOURCES_PATH" => base_path(env('VUEAPP_APPLICATION_PATH','resources/vue-application-v4')), // path dove ci saranno le risorse dell'applicazione
            "VITE_PUBLISH_DIR" => "/roma-vue/data/html-template/",
            // url di ritorno dopo il login
            "VITE_RETURN_URL_LOGIN" => '/dashboard',
            "VITE_VERSION" => env('VUEAPP_VERSION','1.0.0'),
        ],
        'mobile_local' => [
            "VITE_APP_USE_API"=>1,
            "VITE_APP_DYNAMIC_ENV"=>"/data/dynamic-conf.json",
            "VITE_APP_DEV_MENU"=>1,
            "VITE_API_MENU"=>"/api/app-menu",
            "VITE_MODE"=> "dev",
            "VITE_WEBSOCKET_SERVER"=>"ws://" .  env('VUEAPP_DOMAIN','localhost') . ':' . env('VUEAPP_WEBSOCKET_PORT',7071),
            "VITE_WEB_SOCKET_SERVICES"=>"system,db,roles",   // servizi da utilizzare un sottoinsieme dei services definiti sopra
            "APP_TARGET"=> env('APP_URL','localhost'),
            "APP_PORT"=> env('VUEAPP_PORT','8001'),  // porta in ascolto del server npm vite
        ],
        'mobile_production' => [
            "VITE_APP_USE_API"=>1,
            "VITE_APP_DYNAMIC_ENV"=>"/data/dynamic-conf.json",
            "VITE_APP_DEV_MENU"=>0,
            "VITE_API_MENU"=>"/api/app-menu",
            "VITE_WEBSOCKET_SERVER"=>"ws://" .  env('VUEAPP_DOMAIN','localhost') . ':' . env('VUEAPP_WEBSOCKET_PORT',7071),
            "VITE_WEB_SOCKET_SERVICES"=>"system,db,roles",   // servizi da utilizzare un sottoinsieme dei services definiti sopra
        ]
    ],
    "app_folder" =>  base_path(env('VUEAPP_FOLDER','resources')),
    "application_path" => base_path(env('VUEAPP_FOLDER','resources') . '/vue-application-v4'),
    "application_path_mobile" => base_path(env('VUEAPP_FOLDER','resources') . '/mobile-v4'),
    "roma_path" => base_path(env('VUEAPP_FOLDER','resources') . '/roma-vue-4.0.0'),
    "cupparis_primevue_path" => base_path(env('VUEAPP_FOLDER','resources') . '/cupparis-primevue'),
    "php_bin" => env('PHP_BIN','php'),
    // menu applicazione se la proprietà visibile non e' settato la voce viene vista da tutti
    "menu" =>  [
        [
            "label" =>'Dashboard', "icon"=>'fa fa-tachometer-alt', "to"=>'/',
            "visible" => ['Admin'],  // mi aspetto il ruolo per il quale e' visibile
        ],
        [
            "label" =>'Admin',
            'icon' => 'fa-solid fa-toolbox',
            "items" =>[
                [
                    "label"  =>'User', "icon" =>'fa fa-user', "to"=>'/manage/ModelUser',
                    //"visible" => ['Admin','Operatore'],  // mi aspetto il ruolo per il quale e' visibile
                ],
                [
                    "label"  =>'Code', "icon" =>'fa fa-user', "to"=>'/manage/ModelQueue',
                    //"visible" => ['Admin','Operatore'],  // mi aspetto il ruolo per il quale e' visibile
                ],
                [
                    "label"  =>'Pagina Linkata', "icon" =>'fa-regular fa-file', "to"=>'/pagina-linkata'
                ],
            ],
            "visible" => ['Admin'],
        ],
    ]

];
