<template>
    <ion-page>
        <ion-menu content-id="main-content">
          <ion-header>
            <ion-toolbar>
              <ion-title>Menu</ion-title>
            </ion-toolbar>
          </ion-header>
          <ion-content class="ion-padding">
            <SidebarGroupedMenu />
          </ion-content>
        </ion-menu>
      <div id="main-content" class="ion-page">
        <ion-header>
          <ion-toolbar>
            <ion-buttons slot="start">
              <ion-menu-button></ion-menu-button>
            </ion-buttons>
            <ion-title>App</ion-title>
            <ion-buttons slot="end">
                <div v-if="userLoaded" class="flex items-center justify-between gap-8 w-full lg:w-auto">
                    <a
                        v-styleclass="{
                            selector: '#app-sidebar-6',
                            enterFromClass: 'hidden',
                            enterActiveClass: 'animate-fadeinleft',
                            leaveToClass: 'hidden',
                            leaveActiveClass: 'animate-fadeoutleft',
                            hideOnOutsideClick: true
                        }"
                        class="cursor-pointer flex items-center justify-center lg:hidden text-surface-700 dark:text-surface-100 mr-auto"
                    >
                        <i class="pi pi-bars text-xl! leading-none!" />
                    </a>
                    <i class="pi pi-bell text-xl! leading-tight! text-surface-500 dark:text-surface-400 cursor-pointer" />
                    <div class="flex layout-profile-name gap-1 cursor-pointer" @click="toggle">
                        <span class="mt-1">{{ userInfo.name }}</span>
                        <img src="https://primefaces.org/cdn/primevue/images/avatar/amyelsner.png" class="w-8 h-8 rounded-full cursor-pointer" />
                    </div>
                    <Menu ref="menu" id="overlay_menu" :model="menuItems" :popup="true" />
                </div>
            </ion-buttons>
          </ion-toolbar>

        </ion-header>
      <ion-tabs>
        <ion-router-outlet></ion-router-outlet>
        <ion-tab-bar slot="bottom">
          <ion-tab-button tab="tab1" href="/tabs/tab1">
            <ion-icon aria-hidden="true" :icon="triangle" />
            <ion-label>Tab 1</ion-label>
          </ion-tab-button>

          <ion-tab-button tab="tab2" href="/tabs/tab2">
            <ion-icon aria-hidden="true" :icon="ellipse" />
            <ion-label>Tab 2</ion-label>
          </ion-tab-button>

          <ion-tab-button tab="tab3" href="/tabs/tab3">
            <ion-icon aria-hidden="true" :icon="square" />
            <ion-label>Tab 3</ion-label>
          </ion-tab-button>
        </ion-tab-bar>
      </ion-tabs>
      </div>
    </ion-page>
  </template>

  <script setup lang="ts">
  import { IonTabBar, IonTabButton, IonTabs, IonLabel, IonIcon, IonPage, IonRouterOutlet, IonMenu, IonMenuButton, IonButtons, IonHeader, IonToolbar, IonContent, IonTitle } from '@ionic/vue';
  import { ellipse, square, triangle } from 'ionicons/icons';
  import SidebarGroupedMenu from './includes/SidebarGroupedMenu.vue';
  import Badge from "primevue/badge";
  import { ref, onMounted } from 'vue';
  import menuSuperAdmin from "../config/menuSuperAdmin";
  import cs from "cupparis-primevue";
  import {userApp} from  "../stores/userApp";
  import { useRouter } from 'vue-router'
  import {TopbarStatus} from "./TopbarStatus.js";

  const menu = ref();
  const userInfo = ref({});
  const userLoaded = ref(false);
  const router = useRouter();
  const menuPath = ref([]);
  const menuItems = ref([
      {
          label: '',
          items: [
              {
                  label: 'Profilo',
                  icon: 'pi pi-refresh',
                  command() {
                      router.push('/profilo')
                  }
              },
              {
                  label: 'Logout',
                  icon: 'pi pi-upload',
                  command() {
                      router.push('/logout')
                  }
              }
          ]
      }
  ]);


  const navs = ref([
      // {
      //     label: 'Dashboard',
      //     icon: 'pi pi-th-large',
      //     to: ''
      // },
      // {
      //     label: 'Bookmarks',
      //     icon: 'pi pi-bookmark',
      //     to: ''
      // },
      // {
      //     label: 'Team',
      //     icon: 'pi pi-users',
      //     to: ''
      // },
      // {
      //     label: 'Messages',
      //     icon: 'pi pi-comments',
      //     badge: '6',
      //     to: ''
      // }
  ]);

  const selectedNav = ref('Dashboard');
  onMounted(() => {
      setMenu();
      setPath();
      setUserMenu();
  })

  function setMenu() {
      if (import.meta.env.VITE_MODE == 'dev') {
          navs.value.push(menuSuperAdmin)
      }
      navs.value = navs.value.concat(cs.CrudVars.env.appMenu);
  // assegno un id per problemi di ref nei menu di terzo livello
      let mId = 0;
      for (let i in navs.value) {
          if (navs.value[i]) {
              navs.value[i].mId = mId++;
              if (navs.value[i].to) {
                  navs.value[i].command = () => {
                      router.push(navs.value[i].to);
                      menuPath.value = [navs.value[i].label];
                      TopbarStatus().setMenuPath(menuPath.value)
                  }
              }

              let items = navs.value[i].items?navs.value[i].items:[];
              for (let j in items) {
                  navs.value[i].items[j].mId = mId++;
                  if (navs.value[i].items[j].to) {
                      navs.value[i].items[j].command = () => {
                          router.push(navs.value[i].items[j].to);
                          menuPath.value = [navs.value[i].label,navs.value[i].items[j].label];
                          TopbarStatus().setMenuPath(menuPath.value)
                      }
                  }
                  if (navs.value[i].items[j].items) {
                      let subItems = navs.value[i].items[j].items;
                      for (let k in subItems) {
                          subItems[k].command = () => {
                              router.push(subItems[k].to);
                              menuPath.value = [navs.value[i].label, navs.value[i].items[j].label, subItems[k].label];
                              TopbarStatus().setMenuPath(menuPath.value)
                          }
                      }
                  }
              }
          }
      }
  }

  function setPath() {
      menuPath.value = TopbarStatus().menuPath;
      // let currentPath = router.currentRoute.value.path;
      // console.debug(currentPath,'menu',navs.value)
      // for (let i in navs.value) {
      //     if (navs.value[i].to && navs.value[i].to==currentPath) {
      //         menuPath.value = [navs.value[i].label];
      //         break;
      //     }
      //     let items = navs.value[i].items?navs.value[i].items:[];
      //     for (let j in items) {
      //         if (navs.value[i].items[j].to && navs.value[i].items[j].to==currentPath) {
      //             menuPath.value = [navs.value[i].label,navs.value[i].items[j].label];
      //             break;
      //         }
      //         if (navs.value[i].items[j].items) {
      //             let subItems = navs.value[i].items[j].items;
      //             for (let k in subItems) {
      //                 if (subItems[k].to && subItems[k].to==currentPath) {
      //                     menuPath.value = [navs.value[i].label, navs.value[i].items[j].label, subItems[k].label];
      //                 }
      //             }
      //         }
      //     }
      // }
  }

  function setUserMenu() {
      userApp().getUserInfo().then(() => {
          userInfo.value = userApp().userInfo;
          let menuTitle = (userInfo.value.mainrole?userInfo.value.mainrole.name:'');
          if (isDev()) {
              menuTitle+=' Dev';
          }
          menuItems.value[0].label =  menuTitle;
          userLoaded.value = true;
      })
  }

  function isDev() {
      return (import.meta.env.VITE_MODE === 'dev')
  }

  const toggle = (event) => {
      menu.value.toggle(event);
  };
  </script>
