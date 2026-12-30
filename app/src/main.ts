import { createApp } from 'vue';
import { createRouter, createWebHistory } from 'vue-router';

import './main.scss';
import './theme.scss';

import App from './App.vue';
import { enablePwaInstall } from './app';

import { router } from './router';

createApp(App).use(router).mount('#app-root')

enablePwaInstall();
