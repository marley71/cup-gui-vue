<template>
    <ion-page>
      <ion-split-pane content-id="main-content" when="xs">
        <ion-menu content-id="main-content">
          <ion-header>
            <ion-toolbar>
              <ion-title>{{ cs.appName }}</ion-title>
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
              <UserMenu />
            </ion-buttons>
          </ion-toolbar>
        </ion-header>
        <div class="topbar-page-scroll">
          <ion-router-outlet :key="route.fullPath"></ion-router-outlet>
        </div>
      </div>
      </ion-split-pane>
    </ion-page>
  </template>
  
  <script setup lang="ts">
  import cs from "cupparis-primevue";
  import { IonTabBar, IonTabButton, IonTabs, IonLabel, IonIcon, IonPage, IonRouterOutlet, IonMenu, IonMenuButton, IonButtons, IonHeader, IonToolbar, IonContent, IonTitle, IonSplitPane } from '@ionic/vue';
  import { ellipse, square, triangle } from 'ionicons/icons';
  import SidebarGroupedMenu from './includes/SidebarGroupedMenu.vue';
  import { useRoute } from 'vue-router';
  import UserMenu from './includes/UserMenu.vue';
  const route = useRoute();
  
  </script>

  <style>
  ion-split-pane {
    height: 100%;
    --side-width: 240px;
    --side-min-width: 240px;
    --side-max-width: 240px;
  }

  /* La colonna coincide col pannello: il contenuto prende tutto il resto. */
  ion-split-pane > ion-menu {
    flex: 0 0 240px !important;
    width: 240px !important;
    min-width: 240px !important;
    max-width: 240px !important;
    --width: 100%;
    --min-width: 0;
    --max-width: 100%;
  }

  /* Area sotto la toolbar: altezza fissa, scroll sul contenuto reale. */
  #main-content {
    position: relative !important;
    flex: 1 1 auto !important;
    width: auto !important;
    min-width: 0 !important;
    left: auto !important;
    right: auto !important;
    top: 0 !important;
    bottom: 0 !important;
    height: 100% !important;
    overflow: hidden;
  }

  .topbar-page-scroll {
    position: relative;
    flex: 1 1 0;
    height: 0;
    min-height: 0;
    overflow-x: hidden;
    overflow-y: auto;
    -webkit-overflow-scrolling: touch;
  }

  .topbar-page-scroll > ion-router-outlet {
    position: relative !important;
    inset: auto !important;
    display: block;
    width: 100%;
    height: auto !important;
    min-height: 100%;
    contain: none !important;
    overflow: visible !important;
  }

  .topbar-page-scroll .ion-page {
    position: relative !important;
    inset: auto !important;
    height: auto !important;
    min-height: 100%;
    contain: none !important;
    overflow: visible !important;
  }

  .topbar-page-scroll ion-content {
    --overflow: visible;
    position: relative !important;
    height: auto !important;
    flex: none !important;
    contain: none !important;
    overflow: visible !important;
  }

  .topbar-page-scroll ion-content::part(scroll) {
    position: relative !important;
    inset: auto !important;
    height: auto !important;
    overflow: visible !important;
  }
</style>