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
          </ion-toolbar>
        </ion-header>
        <div class="topbar-page-scroll">
          <ion-router-outlet :key="route.fullPath"></ion-router-outlet>
        </div>
      </div>
    </ion-page>
  </template>
  
  <script setup lang="ts">
  import { IonTabBar, IonTabButton, IonTabs, IonLabel, IonIcon, IonPage, IonRouterOutlet, IonMenu, IonMenuButton, IonButtons, IonHeader, IonToolbar, IonContent, IonTitle } from '@ionic/vue';
  import { ellipse, square, triangle } from 'ionicons/icons';
  import SidebarGroupedMenu from './includes/SidebarGroupedMenu.vue';
  import { useRoute } from 'vue-router';
  const route = useRoute();
  </script>

  <style>
  /* Area sotto la toolbar: altezza fissa, scroll sul contenuto reale. */
  #main-content {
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