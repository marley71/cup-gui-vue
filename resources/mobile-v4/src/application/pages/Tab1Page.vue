<template>
  <ion-page>
    <ion-content class="ion-padding">
      <!-- <ExploreContainer name="Tab 1 page" /> -->
      <v-list :conf="confList"></v-list>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import {ref} from 'vue';
import cs from "cupparis-primevue";
import { IonPage, IonContent } from '@ionic/vue';
import ExploreContainer from '@/application/components/ExploreContainer.vue';
console.debug(cs.CrudVars);
const confList = ref(cs.CrudVars.modelConfs.ModelUser().list);
</script>
