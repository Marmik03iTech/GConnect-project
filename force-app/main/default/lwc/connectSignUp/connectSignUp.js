import { LightningElement,track,wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import verifyAccount from '@salesforce/apex/ConnectAppController.verifyAccount';
// import 	connectWhitelogo from '@salesforce/resourceUrl/connectWhitelogo';
import GConnectLogo from '@salesforce/resourceUrl/GconnectLogo';
import 	pageNotFound from '@salesforce/resourceUrl/pageNotFound';
//import 	DSPLogo from '@salesforce/resourceUrl/DSPLogo';
import carouselImages from '@salesforce/resourceUrl/carouselImages';
import { loadScript,loadStyle  } from 'lightning/platformResourceLoader';
//import swiperfiles from '@salesforce/resourceUrl/swiperfiles';
import swiperJs from '@salesforce/resourceUrl/swiperJsUpdated';
import swiperCss from '@salesforce/resourceUrl/swiperCss';
import globalStyle from '@salesforce/resourceUrl/globalStyle';
const DELAY = 3000;
export default class ConnectSignUp extends LightningElement {
    encryptedKey;
    spinner = false;
    globalStyleLoaded = false;
   
    // connectWhitelogo = connectWhitelogo;
    @track connectWhitelogo = `${GConnectLogo}/Connect-Wordmark-Whiteout.png`;
    pageNotFound = pageNotFound;

    carousel1Url = carouselImages + '/carousel1.png';
    carousel2Url = carouselImages + '/carousel2.png';
    carousel3Url = carouselImages + '/carousel3.png';
    carousel4Url = carouselImages + '/carousel4.png';
    carousel5Url = carouselImages + '/carousel5.png';
    carousel6Url = carouselImages + '/carousel6.png';

    DSPLogo;
    DSPContent;
    heroSectionImage;
    secondSectionImage;
    buttonBackGroundColor = '#1A98D5';
    buttonFontColor = '#000000';
    primaryColor = 'black';
    secondaryColor = 'blue';
    mainPage = false;
    signUpButtonVisible = true;
    connectDetailsVisible = false;
    landingPage = true;  
    mainContractorName;
    carouselContent;

    @track fontSizeHeroTitle

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.parameters = currentPageReference.state;
            this.encryptedKey = this.parameters.id;

            verifyAccount({encryptedKey:this.encryptedKey})
            .then((response) => {  
            const parsedResponse = JSON.parse(response);
            console.log('response:--',parsedResponse);   
            if(parsedResponse.scAccount.length !== 0)
            {    
                if(parsedResponse.companyInformation.length !== 0){
                    let row = parsedResponse.companyInformation[0];
                    this.DSPNavbarLogo = row.DSP_Logo__c;
                    this.DSPHeroSectionLogo = row.DSP_Hero_Section_Logo__c;
                    this.DSPContent = row.DSP_Content__c;
                    this.heroSectionImage = row.Hero_Section_background_Image__c;
                    this.secondSectionImage = row.Second_Section_Background_Image__c;
                    this.buttonBackGroundColor = row.Button_Background_Color__c;
                    this.buttonFontColor = row.Button_Font_Color__c;
                    this.primaryColor = row.Primary_Color__c;
                    this.secondaryColor = row.Secondary_Color__c;
                    this.fontSizeHeroTitle = row.Hero_Section_Title_Font_Size__c;
                    this.mainContractorName = row.Main_Contractor__r.Name;
                    this.carouselContent = row.Carousel_Content__c;

                }
                this.landingPage = true;
                this.mainPage = true;   
            }
            else{
                this.landingPage = false;
                } 
                this.spinner = false;   
                
                const style = document.createElement('style');
                style.innerText = `
                .siteforceStarterBody .cCenterPanel {
                    max-width: unset !important;
                }
                .cCenterPanel{
                    margin: 0px !important;
                    padding: 0px !important;
                }

                .siteforceContentArea .comm-layout-column:not(:empty), .siteforceContentArea .comm-layout-column:not(:empty), .slds-col_padded, .slds-col--padded{
                    margin: 0px !important;
                    padding: 0px !important;
                }
                .swiper-wrapper .swiper-slide {
                    text-align: unset !important;
                    border-radius: 30px;
                }
                .swiper-pagination {
                    margin-top: 30px !important;
                    position: unset !important;
                }
                .swiper-pagination-bullet-active {
                    background: #DB4237 !important;
                }
                .swiper-pagination-bullet {
                    width: 30px !important;
                    height: 6px !important;
                    border-radius: 10px !important;
                }
                .swiper-pagination-bullet.swiper-pagination-bullet-active {
                    width: 60px !important;
                }

                .hero_section{
                    background-image: url(${this.heroSectionImage});    
                }
                .hero_message{
                    font-size: clamp(35px, 4vw,${this.fontSizeHeroTitle ? this.fontSizeHeroTitle + 'px' : '45px'})   
                }
                .getting_btn button { 
                    background-color: ${this.buttonBackGroundColor};
                    color: ${this.buttonFontColor};
                }
                svg path { 
                    fill: ${this.buttonBackGroundColor};
                }

                .primaryContent { 
                    color: ${this.primaryColor};
                }

                .secondaryContent { 
                    color: ${this.secondaryColor} !important;
                }
            `;
                setTimeout(() => {
                this.template.querySelector('.overrideStyle').appendChild(style);


            }, 100);    


            })
            .catch((error) => {
                console.log('Error:', error);
                this.spinner = false;      
            });
        }
    }

    connectedCallback(){
        this.spinner = true;
       

        Promise.all([
            
            loadScript(this, swiperJs + '/Swiper/swiper-bundle-updated.js'),
            loadStyle(this, swiperCss),
            loadStyle(this, `${globalStyle}/global.css`)
            // loadStyle(this, globalConnectCss)
       
        ])
        .then(() => {
                console.log('Global styles loaded successfully');
               setTimeout(function(){this.initializeSlickSlider(); }.bind(this),1000)    
         
        })
        .catch(error => {
            console.error('Error loading Swiper.js', error);
        });
       

    }


    initializeSlickSlider() {
        var swiperEl=this.template.querySelector('.mySwiper');
        if(swiperEl==undefined) return;
				var el=document.createElement('div');
				el.classList='swiper-pagination';
				swiperEl.appendChild(el);
         new window.Swiper(swiperEl, {
						  slidesPerView: 3,
            spaceBetween: 30,
            freeMode: true,
						  direction: 'horizontal',
						 loop: true,
						 autoplay: {
								 delay: 5000, // Delay between transitions in milliseconds (5 seconds)
								 disableOnInteraction: false
						 },
             pagination: {
                el: '.swiper-pagination',
                clickable: true
            },
						 breakpoints:{
								 0: {
										 slidesPerView: 1,
								 },
								 520: {
										 slidesPerView: 2,
								 },
								 950: {
										 slidesPerView: 3,
								 },
						 }
        });
        
    }

    

   callSignUp(){
    this.mainPage = false;
    this.signUpButtonVisible = false;
    this.connectDetailsVisible = true;
   } 
}