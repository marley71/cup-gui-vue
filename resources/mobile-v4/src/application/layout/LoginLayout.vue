<template>
   <ion-router-outlet :key="route.fullPath"></ion-router-outlet>
</template>

<script setup lang="ts">
import { IonRouterOutlet } from '@ionic/vue';
import { useRoute } from 'vue-router';
const route = useRoute();
</script>
