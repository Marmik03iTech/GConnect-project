import { LightningElement } from 'lwc';
import swiperJs from '@salesforce/resourceUrl/swiperJs';
import swiperCss from '@salesforce/resourceUrl/swiperCss';
import swiperFiles from '@salesforce/resourceUrl/swiper';
import glideFiles from '@salesforce/resourceUrl/glideFiles';
import { loadScript,loadStyle  } from 'lightning/platformResourceLoader';

export default class Swiper extends LightningElement {
    connectedcallback(){
        Promise.all([
            
            loadStyle(this, glideFiles+'/splide.min.css'),
            loadScript(this, glideFiles+'/splide.min.js'),
            // loadStyle(this, globalConnectCss)
       
        ])
        .then(() => {
            console.log('loaded');
           setTimeout(function(){
                
                this.initializeSlickSlider();    
           }.bind(this),3000);
        })
        .catch(error => {
            console.error('Error loading Swiper.js', error);
        });
    }

    initializeSlickSlider() {
        

        new Splide( this.template.querySelector('.splide'), {
            type    : 'loop',
            autoplay: 'pause',
            perPage : 3,
          } );
    }
}