import { LightningElement, track, wire, api } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import verifyAccount from '@salesforce/apex/ConnectAppController.verifyAccount';
import getSubContractorDetails from '@salesforce/apex/ConnectAppController.getSubContractorDetails';
import prefferLanguage from '@salesforce/apex/ConnectAppController.prefferLanguage';
import nationality from '@salesforce/apex/ConnectAppController.nationality';
import updateDetails from '@salesforce/apex/ConnectAppController.updateDetails';
import fetchAddress from '@salesforce/apex/AddressAPIController.fetchAddress';
import fetchFullAddress from '@salesforce/apex/AddressAPIController.fetchFullAddress';
import 	CongratulationsImage from '@salesforce/resourceUrl/CongratulationsImage';
import 	existingDriverCongratulationImage from '@salesforce/resourceUrl/existingDriverCongratulation';
import 	powerByLogo from '@salesforce/resourceUrl/powerByLogo';
import { loadScript,loadStyle  } from 'lightning/platformResourceLoader';

import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';
import uploadImages from '@salesforce/apex/ImageUploaderController.saveCapturedImages';
import uploadFile from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';
import saveProfilePhoto from '@salesforce/apex/ImageUploaderController.saveProfilePhoto';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

// import datajs from '@salesforce/resourceUrl/data8js';
import TCpdf from '@salesforce/resourceUrl/TCpdf';
// import vimeo from '@salesforce/resourceUrl/vimeo';
export default class ConnectDetails extends LightningElement {

    powerByLogo = powerByLogo;
    buttonBackGroundColor = '#1A98D5';
    buttonFontColor = '#000000';
    primaryColor = 'black';
    secondaryColor = 'blue';
    MAX_FILE_SIZE = 2048000; // 2 MB //5242880; // 5 MB in bytes

    spinner = false;
    errorMessage;
    editMode = true;
    lastConfirmStage;
    haveUTRNumber;
    // pdfUrl = TCpdf;

    signUpPage = true;
    confirmBasicDetailsPage = false;
    confirmAddressDetailsPage = false;
    confirmEmergencyContactpage = false;
    confirmGovtGatewayDetailspage = false;
    confirmVideoDetailsPage = false;
    confirmServicePlanDetailsPage = false;
    confirmServiceTermsDetailsPage = false;
    confirmBankDetailsPage = false;
    confirmProfilePicture = false;
    confirmForm64Page = false;
    confirmDrivingLicensePage = false;
    congratulationsPage = false;

    isButtonDisabled = false;

    isUTREntryDisabled = true;
    isVATEntryDisabled = true;
    isGovDetDisabled = true;
    //confirmVideoDetailsPage = true

    showCongratsImg = false;
    fileErrorMessage = false;
    fileErrorDLMessage = false;

    showAccessCode = false;
    showFileUploadCombo = false;
    isRTWDoc = false;
    citizenshipIsEEU = false;
    showRTWExpiryDate = false;
    


    @track encryptedKey;
    accountName;
    GDPRStatement;
    signOffersNews;
    firstName;
    lastName;
    email;
    phone = '+44';
    preferredLanguage = 'English'; 

    previosAddressVisible = true;
    addressLine1;
    addressLine2;
    town;
    country;
    postCode;
    previousAddressLine1;
    previousAddressLine2;
    previousTown;
    previousCountry;
    previousPostCode;
    nationalInsNumber;
    dateOfBirth;
    dateSCMoved;
    nationality;
    EmergencyContactName;
    EmergencyContactRelation;
    EmergencyContactNumber = '+44';

    uniqueTaxRefNumber = 'No';
    URTNumberEntry;
    VATNumber = 'No';
    VATNumberEntry;
    KnowGovtGatewayDetails = 'No';
    GovtGatewayEntry;
    govtGatewayUsername;
    govtGatewayPassword;

    bankAccountName;
    bankAccountNo;
    sortCode;

    videoSrc;
   @track videoId;

    @track existingSCDetails = [];
    @track productList = [];
    @track productDefaultList = [];
    @track vatRegisteredProducts = [];
    @track collectDetails = {};
    @track collectBasicDetails = {};
    @track collectAddressDetails = {};
    @track collectEmergancyContactDetails = {};
    @track collectGovtGatewayDetails = {};
    @track collectVideoDetails = {};
    @track collectServicePlanDetails = {};
    @track collectServiceTermsDetails = {};
    @track collectForm64Details = {};
    @track collectLicenseDetails = {};
    @track collectBankDetails = {};

    

    @track activeTab = 'tab-default-1';
    @track tab1Selected = true;
    @track tab2Selected = false;
    @track tab3Selected = false;

    @track prefferLanguageList = [];
    @track nationalityList = [];

    @track showPlayButton = false;
    @track showVideo = false;

    @track maxDate;
    @track CongratulationsImage;
    @track existingDriverCongratulationImage;
    @track accountId;
    @track DSPName;
    @track isTermcondition = false;
    @track opelGDPRModalSection = false;
    @track exisingDriverContent = false;

    @track endUser;
    @track selectedDepot;

    @track currentAddressOptions  = [];
    showCurrentAddress = false;
    selectedCurrentAddress = '';
    @track previousAddressOptions  = [];
    showPreviousAddress = false;
    selectedPreviousAddress = '';

    /*Picklist Options*/
    @track cIStatus_option = [];
    @track rtw_option = [];
    @track filtered_rtw_option = [];
    @track settledStatus_option = [];
    @track bioEvi_option = [];
    @track licenseTypes_option = [];
    @track licenseCategory_option = [];

    @track uploadFiles = [];
    @track profileFiles = [];
    @track capturedFiles = [];

    @track frontDocFiles = [];
    @track backDocFiles = [];
    @api fileModuleError='';
    @api isFileModuleError = false;

    @track recordId;
    @track showCboxCategoryError = false;
    @track showBioEviError = false;

    @track isProfileUploadOpned = false;
    @track displayProfile = [];
    @track selectedRTWOption;

    @track showImageCaptureModal = false;
    @track showFileUploadModal = false;
    @track showProfileUploadModal = false;

    @track uploadFileFlag = false;
    @track capturedFileFlag = false;
    @track profileFlag = false;

    @track uploadType = 'None'

    updateErrorMessage = '';
    isError = false;

    get questions() {
        return [
            { label: "Yes", value: "Yes" },
            { label: "No", value: "No" },
            { label: "Yes but I will provide it later", value: "Yes but I will provide it later" }
        ];
    }

    get fileUploadType() {
        return [
            { label: "--None--", value: 'None' },
            { label: "Upload File", value: "Upload File" },
            { label: "Capture Image", value: "Capture Image" }
            //{ label: "Upload Profile", value: "Upload Profile" }
        ];
    }

    get fileUploadTypeDL() {
        return [
            { label: "--None--", value: 'None' },
            { label: "Upload File", value: "Upload File" },
            { label: "Capture Image", value: "Capture Image" }
        ];
    }

    @track allowedRTWOptions = {
        'British passport/UK National': [   {"label": "British passport","value": "British passport"},
                                            {"label": "British Birth or Adoption Certificate","value": "British Birth or Adoption Certificate"},
                                            {"label": "Naturalisation","value": "Naturalisation"}
                            ],
        'Rest Of The World': [  
                                { "label": "Work Visa", "value": "Work Visa"},
                                { "label": "Work Permit","value": "Work Permit"},
                                { "label": "Other","value": "Other"}
                            ],
    };

    /*get optionBioEvi() {
        return [
            { label: "Yes", value: "Yes" },
            { label: "No", value: "No" }
        ];
    }*/






    handleTabClick1(event) {
        const selectedTabId = event.target.id.split('__item')[0];
        
        this.tabs = this.productList.map(tab => {
            if (tab.tabId.split('__item')[0] === selectedTabId) {
                 //console.log('tab.tabId',tab.tabId);
                 //console.log('selectedTabId',selectedTabId);
                tab.isSelected = true;
                tab.tabClass = 'slds-tabs_default__item slds-is-active';
                tab.contentClass = 'slds-tabs_default__content slds-show';
            } else {
                 //console.log('tab.tabId else',tab.tabId);
                 //console.log('selectedTabId else',selectedTabId);
                tab.isSelected = false;
                tab.tabClass = 'slds-tabs_default__item';
                tab.contentClass = 'slds-tabs_default__content slds-hide';
            }
            return tab;
        });

        this.tabs = this.vatRegisteredProducts.map(tab => {
            if (tab.tabId.split('__item')[0] === selectedTabId) {
                 //console.log('tab.tabId',tab.tabId);
                 //console.log('selectedTabId',selectedTabId);
                tab.isSelected = true;
                tab.tabClass = 'slds-tabs_default__item slds-is-active';
                tab.contentClass = 'slds-tabs_default__content slds-show';
            } else {
                 //console.log('tab.tabId else',tab.tabId);
                 //console.log('selectedTabId else',selectedTabId);
                tab.isSelected = false;
                tab.tabClass = 'slds-tabs_default__item';
                tab.contentClass = 'slds-tabs_default__content slds-hide';
            }
            return tab;
        });
    }

    callConfirmServicePlan(event) {
        const selectedPlan = event.target.dataset.id;
        // Add your logic for confirming service plan
    }


    opelGDPRModal(){
        this.opelGDPRModalSection = true;
    }
    closeGDPRModal(){
        this.opelGDPRModalSection = false;
    }


    // For Getting the PickList Values from the Account object for listed fields 
        @wire(getMultiplePicklistValues, { objectName: 'Account', fieldNames: ['Biometric_Evidence__c', 'Right_to_work_document__c', 'Settled_Status__c', 'Citizenship_Immigration_status__c', 'Type_of_licence__c', 'Additional_licence_categories__c'] })
        wiredPicklistOptions({error, data}){
            if(data){
                 //console.log('Error in getting Picklist Values:', data);
                if(data.Citizenship_Immigration_status__c){
                    this.cIStatus_option = data.Citizenship_Immigration_status__c.map(value => {
                        return { label: value, value: value };
                    });
                }
                if(data.Settled_Status__c){
                    this.settledStatus_option = data.Settled_Status__c.map(value => {
                        return { label: value, value: value };
                    });
                }
                if(data.Right_to_work_document__c){
                    this.rtw_option = data.Right_to_work_document__c.map(value => {
                        return { label: value, value: value };
                    });
                }
                if(data.Biometric_Evidence__c){
                    this.bioEvi_option = data.Biometric_Evidence__c.map(value => {
                        return { label: value, value: value };
                    });
                }
                if(data.Type_of_licence__c){
                    this.licenseTypes_option = data.Type_of_licence__c.map(value => {
                        return { label: value, value: value };
                    });
                }
                if(data.Additional_licence_categories__c){
                    this.licenseCategory_option = data.Additional_licence_categories__c.map(value => {
                        return { label: value, value: value };
                    });
                }
                 //console.log('this.rtw_option:-->>>', this.rtw_option);
                 //console.log('this.cIStatus_option:-->>>', this.cIStatus_option);
            }else if (error) {
                console.error('Error in getting Picklist Values:', error);
            }
        }







    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.parameters = currentPageReference.state;
            this.encryptedKey = this.parameters.id;
        }
    }

    handleTabClick(event) {
        const tabId = event.target.id.split('__item')[0];
        this.activeTab = tabId;
        this.updateTabSelection(tabId);
    }

    updateTabSelection(tabId) {
         //console.log('tabId',tabId);
        if (tabId ===  'tab-default-1') {
            this.tab1Selected = true;
            this.tab1Class = 'slds-is-active';
            this.tab2Class = '';
            this.tab3Class = '';
            this.tab2Selected = false;
            this.tab3Selected = false;
        }
        else if(tabId === 'tab-default-2'){
            this.tab1Class = '';
            this.tab2Class = 'slds-is-active';
            this.tab3Class = '';
            this.tab1Selected = false;
            this.tab2Selected = true;
            this.tab3Selected = false;
        }
        else if(tabId === 'tab-default-3'){
            this.tab1Class = '';
            this.tab2Class = '';
            this.tab3Class = 'slds-is-active';
            this.tab1Selected = false;
            this.tab2Selected = false;
            this.tab3Selected = true;
        }        
       
    }

    handleVideoEnd() {
        this.isButtonDisabled = false;
    }
  

    connectedCallback(){
       
        this.CongratulationsImage = CongratulationsImage;
        this.existingDriverCongratulationImage = existingDriverCongratulationImage;

    

                this.updateTabSelection(this.activeTab);
                this.spinner = true;
                verifyAccount({encryptedKey:this.encryptedKey})
                .then((response) => {    
                    
                    const parsedResponse = JSON.parse(response);
                     //console.log('response:--',parsedResponse);   
                    if(parsedResponse.scAccount.length !== 0)
                    {
                        let row = parsedResponse.scAccount[0];
                        this.GDPRStatement = row.GDPR_Statement__c;
                        this.signOffersNews = row.Sign_Offers_News__c;
                        this.DSPName = row.Main_Contractor__r.Name;
                        this.recordId = row.Id;
                        
                        if(parsedResponse.companyInformation.length !== 0){
                            let row = parsedResponse.companyInformation[0];         
                            this.buttonBackGroundColor = row.Button_Background_Color__c;
                            this.buttonFontColor = row.Button_Font_Color__c;
                            this.primaryColor = row.Primary_Color__c;
                            this.secondaryColor = row.Secondary_Color__c;
                            
                            
                            
                        }
                        
                    }
                    this.spinner = false;
                    this.collectDetails['GDPRStatement'] = this.GDPRStatement;
                        this.collectDetails['signOffersNews'] = this.signOffersNews;
                    const style = document.createElement('style');
                    style.innerText = `
                    
                    .slds-input:active, .slds-input:focus {
                        box-shadow: none;
                        border-color: red !important;
                        background-color: #FFFFFF;
                    }
                    input.slds-input {
                        background-color: #FFFFFF;
                        border: 1px solid #B2B4C3;
                        border-radius: 8px;
                      }
                      label.slds-form-element__label.slds-no-flex {
                        color: #0C101F;
                      }
                      lightning-combobox label {
                        color: #0C101F !important;
                      }
                      .slds-tabs_default__item.slds-is-active:after {
                        background-color: unset !important;
                      }

                      .confirmButton{ 
                        background-color: ${this.buttonBackGroundColor} !important;
                        color: ${this.buttonFontColor} !important;
                    }
                      .Paymentsbtn{ 
                        background-color: ${this.buttonBackGroundColor} !important;
                        color: ${this.buttonFontColor} !important;
                    }
                      .confirmButton2{ 
                        background-color: ${this.buttonBackGroundColor} !important;
                        color: ${this.buttonFontColor} !important;
                    }
                      .BussinessPlan_bottom .slds-is-active{ 
                        background-color: ${this.buttonBackGroundColor} !important;
                        color: ${this.buttonFontColor} !important;
                    }

                    .primaryContent { 
                        color: ${this.primaryColor} !important;
                    }

                    .secondaryContent { 
                        color: ${this.secondaryColor} !important;
                    } 

                    .fileBtn button{
                        background-color: #DB4237; 
                        color: #ffffff; 
                        border: none;
                        border-radius: 4px;
                        font-size: 13px;
                    }
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                    .fileBtn button:hover{
                        background-color: #DB4237 !important; 
                        transform:unset !important;
                    }

                    //svg path {
                    //    fill: #DB4237 !important;
                    //}
                
                    .slds-button_brand, .slds-button--brand{
                        --slds-c-button-color-background: #DB4237 !important;
                        --slds-c-button-color-border: #DB4237 !important;
                    }
                    .slds-button_brand, .slds-button--brand:hover{
                        --slds-c-button-color-background: #DB4237 !important;
                        --slds-c-button-color-border: #DB4237 !important;
                    }


                    .fileBtn button svg path {
                        fill: #ffffff !important;
                    }
                    
                    .dateOfBirth {
                        width:100% !important;
                    } 
                    .dateOfBirth input{
                        width:100% !important;
                    } 

                    .gdpr_modal svg path {
                        fill: white;                    
                    }

                    .slds-checkbox_toggle .slds-checkbox_faux_container .slds-checkbox_faux{
                        border-color: #DB4237;
                        background-color: #DB4237;
                    }

                    .biometric-radio .slds-form-element__control .slds-radio {
                        display: inline
                    }

                    // .slds-radio [type=radio]:checked+.slds-radio__label .slds-radio_faux:after {
                    //     background-color: #d32f2f !important;
                    // }

                    .fileUploadModal  .slds-modal__container {
                        max-width: 60rem !important;
                        min-width: 50rem !important;
                    }

                    @media (max-width: 991.98px){ 
                        .fileUploadModal  .slds-modal__container {
                            min-width: 35rem !important;
                        }
                    }
                    @media (max-width: 767.98px){ 
                        .fileUploadModal  .slds-modal__container {
                        max-width: unset !important;
                            min-width: unset !important;
                        }
                    }

                `;
                    setTimeout(() => {
                    this.template.querySelector('.overrideStyle').appendChild(style);

                    // -------------------------------------- Meta Tag Start-------------------------------

                        const metaTag = document.createElement('meta');
                        // Set attributes for viewport meta tag
                            metaTag.setAttribute('name', 'viewport');
                            metaTag.setAttribute('content', 'width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no');
                            // Append meta tag to document head
                            document.head.appendChild(metaTag);
                    
                    

                    // -------------------------------------- Meta Tag End -------------------------------

                    }, 100);

                    const numLiElements = document.querySelectorAll('.slds-tabs_default__nav li').length;
                    const liWidth = `${100 / numLiElements}%`;

                    // Apply the calculated width to each li element
                    document.querySelectorAll('.slds-tabs_default__nav li').forEach(li => {
                        li.style.width = liWidth;
                    });


                })
                .catch((error) => {
                     //console.log('Error:', error);
                    this.spinner = false;
                });

            prefferLanguage()
                .then((response) => {               
                     //console.log('response is-- ',response);
                    var prefferLanguageResult = JSON.parse(response);
                    for(var i=0;i<prefferLanguageResult.length;i++){
                        this.collectprefferLanguage = {
                        'label': prefferLanguageResult[i],
                        'value': prefferLanguageResult[i]
                    };
                    this.prefferLanguageList = [...this.prefferLanguageList, this.collectprefferLanguage];
                    }
                })
                .catch((error) => {
                     //console.log('Error:', error);
                    this.spinner = false;
                });

            nationality()
                .then((response) => {               
                    var nationalityResult = JSON.parse(response);
                    for(var i=0;i<nationalityResult.length;i++){
                        this.collectnationality = {
                        'label': nationalityResult[i],
                        'value': nationalityResult[i]
                    };
                    this.nationalityList = [...this.nationalityList, this.collectnationality];
                    }
                })
                .catch((error) => {
                     //console.log('Error:', error);
                    this.spinner = false;
                });   

                
    }

    enableEditMode(){
        this.editMode = false;
    }

    callSignUp(){ 
         console.log('HERE HERE 1');
        this.spinner = true;
        this.collectDetails['lastConfirmStage'] = 'Sign Up';
        this.collectDetails['encryptedKey'] = this.encryptedKey;
        
        getSubContractorDetails({email:this.collectDetails['signUpEmail'],encryptedKey:this.encryptedKey})
            .then((response) => {
                let ConnectVideo;

                const parsedResponse = JSON.parse(response);
                    if(parsedResponse.scAccount.length !== 0)
                    {
                    this.spinner = false;
                    this.signUpPage = false;
                    let row = parsedResponse.scAccount[0];
                    this.accountId = row.Id;
                    this.accountName = row.Name;
                     //console.log('this.accountName==> ', this.accountName);
                    ConnectVideo = parsedResponse.connectVideo[0];  
                     //console.log('parsedResponse.Email__c',row.Email__c);
                    this.productList = parsedResponse.products;
                    this.productDefaultList = parsedResponse.productsDefault;
                     //console.log('All Product',this.productList);
                    // if (parsedResponse.products) {
                    //     // let isFirstMostPopularSelected = false; 
                    //     this.productList = parsedResponse.products.map((product, index) => {
                    //         // const isSelected = product.VAT_Registration_Product__c && !isFirstMostPopularSelected; 
                    //         // if (isSelected) {
                    //         //     isFirstMostPopularSelected = true; // Set the flag to true after the first most popular product is selected
                    //         // }
                    //         return {
                    //             ...product,
                    //             className: `tab${index + 1}Class`, 
                    //             contentId: `tab-default-${index + 1}`,
                    //             tabId: `tab-default-${index + 1}__item`,
                    //             tabClass: index == 0 ? 'slds-tabs_default__item slds-is-active' : 'slds-tabs_default__item',
                    //             contentClass: index == 0 ? 'slds-tabs_default__content slds-show' : 'slds-tabs_default__content slds-hide',
                    //             isSelected: index == 0,
                    //             priceDataPopular:product.Is_Most_Popular__c ? 'price_data price_data_popular' : 'price_data'
    
                    //         };
                    //     });
                    //     // if (!isFirstMostPopularSelected && this.productList.length > 0) {
                    //     //     this.productList[0].isSelected = true;
                    //     //     this.productList[0].tabClass = 'slds-tabs_default__item slds-is-active';
                    //     //     this.productList[0].contentClass = 'slds-tabs_default__content slds-show';
                    //     //     this.productList[0].priceDataPopular = 'price_data price_data_popular';
                    //     // }
                    // }

                    if (parsedResponse.products) {
                        let vatIndex = 0;
                        this.productList = parsedResponse.products.map((product, index) => {
                            if (product.VAT_Registration_Product__c) {
                                 //console.log('index',index);
                                this.vatRegisteredProducts.push({
                                    ...product,
                                     Amount__c: product.Amount__c !== undefined ? product.Amount__c.toFixed(2) : undefined,
                                    className: `tab${vatIndex + 1}Class`, 
                                    contentId: `tab-default-${vatIndex + 1}`,
                                    tabId: `tab-default-${vatIndex + 1}__item`,
                                    tabClass: vatIndex == 0 ? 'slds-tabs_default__item slds-is-active' : 'slds-tabs_default__item',
                                    contentClass: vatIndex == 0 ? 'slds-tabs_default__content slds-show' : 'slds-tabs_default__content slds-hide',
                                    isSelected: vatIndex == 0,
                                    priceDataPopular: product.Is_Most_Popular__c ? 'price_data price_data_popular' : 'price_data'
                                });
                                vatIndex++;
                                return null; // Exclude this product from productList
                            } else {
                                const newIndex = index - this.vatRegisteredProducts.length;
                                return {
                                    ...product,
                                     Amount__c: product.Amount__c !== undefined ? product.Amount__c.toFixed(2) : undefined,
                                    className: `tab${newIndex + 1}Class`, 
                                    contentId: `tab-default-${newIndex + 1}`,
                                    tabId: `tab-default-${newIndex + 1}__item`,
                                    tabClass: newIndex == 0 ? 'slds-tabs_default__item slds-is-active' : 'slds-tabs_default__item',
                                    contentClass: newIndex == 0 ? 'slds-tabs_default__content slds-show' : 'slds-tabs_default__content slds-hide',
                                    isSelected: newIndex == 0,
                                    priceDataPopular: product.Is_Most_Popular__c ? 'price_data price_data_popular' : 'price_data'
                                };
                            }
                        }).filter(product => product !== null); // Filter out null values
                        
                        // Filter out VAT registered products and remove them from productList
                        this.vatRegisteredProducts.forEach(vatProduct => {
                            const index = this.productList.findIndex(product => product.Id === vatProduct.Id);
                            if (index !== -1) {
                                this.productList.splice(index, 1);
                            }
                        });
                        if (this.vatRegisteredProducts.length > 0) {
                            this.vatRegisteredProducts[0].isSelected = true;
                        }
                    }
                    
                    
                    

                     //console.log('product list ',this.productList);
                     //console.log('this.vatRegisteredProducts list ',this.vatRegisteredProducts);

                    //this.existingSCDetails = JSON.parse(response);
                    //let row = this.existingSCDetails[0];
                    this.firstName = row.First_Name__c;
                    this.lastName = row.Last_Name__c;
                    this.email = row.Email__c;
                    this.phone = row.Phone != null ? row.Phone : '+44';
                    this.preferredLanguage = row.Preffered_Language__c;

                    if (row.End_User__c) {
                        this.endUser = row.End_User__r.Name;
                    }
                    if (row.SC_Depot__c) {
                        this.selectedDepot = row.SC_Depot__r.Name;
                    }

                    if (row.Is_Existing_Driver__c) {
                        this.exisingDriverContent = true;
                    } else {
                        this.exisingDriverContent = false;
                    }

                   
                    this.lastConfirmStage = row.Last_Confirmed_Stage__c;
                     //console.log('row.Last_Confirmed_Stage__c--> ', row.Last_Confirmed_Stage__c);
                     //console.log('this.lastConfirmStage--> ', this.lastConfirmStage);
                    this.collectGovtGatewayDetails['uniqueTaxRefNumber'] = row.Do_You_Have_Unique_Tax_Reference_Number__c;
                    this.errorMessage = '';

                    if(this.lastConfirmStage == 'Sign Up'){
                        this.confirmBasicDetailsPage = true;
                    }
                    if(this.lastConfirmStage == 'Basic Details'){
                        this.confirmAddressDetailsPage = true;
                    }
                    if(this.lastConfirmStage == 'Address Details'){
                        this.confirmEmergencyContactpage = true;
                    }
                    if(this.lastConfirmStage == 'Emergency Contact'){
                        this.confirmGovtGatewayDetailspage = true;
                    }
                    if(this.lastConfirmStage == 'GovtGateway Details'){
                        this.confirmVideoDetailsPage = true;
                    }
                    if(this.lastConfirmStage == 'Video'){
                        this.confirmServicePlanDetailsPage = true;
                    }
                    if(this.lastConfirmStage == 'Service Plan'){
                        if (row.Do_You_Have_Unique_Tax_Reference_Number__c == 'Yes') {
                            this.confirmAddOnServicePlan = true;
                        }else {
                            // this.confirmForm64Page = true;
                            if (row.SC_Product__c) {
                                this.confirmServiceTermsDetailsPage = true;
                            }else {
                                //this.confirmForm64Page = true;
                                this.confirmProfilePicture = true;
                                //this.confirmBankDetailsPage = true;
                            }
                        }
                        
                    }
                    if(this.lastConfirmStage == 'Service AddOn Plan'){
                        if (row.SC_Product__c) {
                            this.confirmServiceTermsDetailsPage = true;
                        }else {
                            //this.confirmForm64Page = true;
                            this.confirmProfilePicture = true;
                            //this.confirmBankDetailsPage = true;
                        }
                    }
                    if(this.lastConfirmStage == 'Service Terms'){
                        //this.confirmForm64Page = true;
                        this.confirmProfilePicture = true;
                        //this.confirmBankDetailsPage = true;

                    }
                    if(this.lastConfirmStage == 'Profile Picture'){
                        this.confirmForm64Page = true;
                    }
                    if(this.lastConfirmStage == 'Right To Work'){
                        //this.confirmBankDetailsPage = true;
                        this.confirmDrivingLicensePage = true;
                         //console.log('this.confirmDrivingLicensePage->> ', this.confirmDrivingLicensePage);
                    }
                    if(this.lastConfirmStage == 'Driving License'){
                        this.confirmBankDetailsPage = true;
                        // this.congratulationsPage = true;
                        // setTimeout(() => {
                        //     const congratulationImage = this.template.querySelector('.Congratulation_image');
                        //     if (congratulationImage) {
                        //         congratulationImage.style.display = 'none';
                        //     } else {
                        //         console.error("Element with class 'Congratulation_image' not found.");
                        //     }
                        // }, 100);
                        
                    }
                    if(this.lastConfirmStage == 'Bank Details'){
                        this.congratulationsPage = true;
                    }

                        if (ConnectVideo) {
                             //console.log('ConnectVideo@@@',ConnectVideo);
                            this.videoId = ConnectVideo.Video_Id__c;
                        }
                     //console.log('this.videoId',this.videoId);

                }else{
                    this.spinner = false;
                    this.errorMessage = 'Opps! Please Enter Valid Email Address...';
                }

            })
            .catch((error) => {
                 //console.log('Error:', error);
                this.spinner = false;
            });
    }

    renderedCallback() {
        // Calculate the width for each li element
        const numLiElements = this.template.querySelectorAll('.slds-tabs_default__nav li').length;
        const liWidth = `${100 / numLiElements}%`;
    
        // Apply the calculated width to each li element
        this.template.querySelectorAll('.slds-tabs_default__nav li').forEach(li => {
            li.style.width = liWidth;
        });
    }

    onchangeBasicDetails(event){
        let name = event.target.name;
        let value = event.target.value.trim();

        if (name == 'email') {
            const emailRegex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.(com|co\.uk)$/;

            if (!emailRegex.test(value)) {
                event.target.setCustomValidity("Email must have @ and .com, .co.uk ");
            } else {
                event.target.setCustomValidity("");;
            }
        }
        this.collectBasicDetails[event.target.name] = value;
    }  
    
    onchangeAddressDetails(event){
        let name = event.target.name;
        let value = event.target.value.trim();
        if (name == 'nationalInsNumber') {
            const pattern = /^[A-Za-z]{2}\d{6}[A-Za-z]{1}$/;

            if (!pattern.test(value)) {
                event.target.setCustomValidity("National Insurance Number must be in the format: AA123456A");
            } else {
                event.target.setCustomValidity(""); // Reset custom validity message
            }
             //console.log('value@@',value);
        }
        if (name == 'dateOfBirth') {
            const selectedDate = new Date(event.target.value);
            const minDate = new Date();
            minDate.setFullYear(minDate.getFullYear() - 18);
            if (selectedDate > minDate) {
                event.target.setCustomValidity("Your age must be at least 18 years ago.");
            } else {
                event.target.setCustomValidity("");
            }
        }
        if(name == 'dateSCMoved'){
            const threeYearsAgo = new Date();
            threeYearsAgo.setFullYear(threeYearsAgo.getFullYear() - 3);
            const selectedDate = new Date(value);
            if (selectedDate >= threeYearsAgo) {
                this.previosAddressVisible = false;
            } else {
                this.previosAddressVisible = true;
            }
        }
        if (name === 'postCode') {
            const pattern = /^([A-Za-z]{1,2}\d[A-Za-z\d]? ?\d[A-Za-z]{2}|GIR ?0A{2})$/;
            if (!pattern.test(value)) {
                event.target.setCustomValidity("Please enter a valid postcode in the format");
            } else {
                event.target.setCustomValidity(""); // Reset custom validity message
            }
        }
        if (name === 'previousPostCode') {
            const pattern = /^([A-Za-z]{1,2}\d[A-Za-z\d]? ?\d[A-Za-z]{2}|GIR ?0A{2})$/;
            if (!pattern.test(value)) {
                event.target.setCustomValidity("Please enter a valid postcode in the format");
            } else {
                event.target.setCustomValidity(""); // Reset custom validity message
            }
        }
        if (name === 'addressLine1') {
            this.addressLine1 = event.target.value;
            this.fetchData(name);
        }
        if (name === 'previousAddressLine1') {
            this.previousAddressLine1 = event.target.value;
            this.fetchData(name);
        }
        this.collectAddressDetails[event.target.name] = event.target.value;
        
    }
    fetchData(name) {
         //console.log('this.addressLine1@@',this.addressLine1);
        if (name === 'addressLine1') {
            fetchAddress({ searchAddress: this.addressLine1 })
            .then(result => {
                    // Handle the response data
                     //console.log('Response:', result);
                    if (result.Results && result.Results.length > 0) {
                        this.showCurrentAddress = true;
                        this.currentAddressOptions  = result.Results.map(item => {
                            return {
                                    label: item.label,
                                    value: item.value
                                };
                            });
                    }else {
                        this.showCurrentAddress = false;
                        this.currentAddressOptions = [];
                        this.selectedCurrentAddress = '';  
                    } 
            })
            .catch(error => {
                console.error('Error fetching address:', error);
            });
        }else if (name === 'previousAddressLine1') {
            fetchAddress({ searchAddress: this.previousAddressLine1 })
            .then(result => {
                    // Handle the response data
                     //console.log('Response:', result);
                    if (result.Results && result.Results.length > 0) {
                        this.showPreviousAddress = true;
                        this.previousAddressOptions  = result.Results.map(item => {
                            return {
                                    label: item.label,
                                    value: item.value
                                };
                            });
                    }else {
                        this.showPreviousAddress = false;
                        this.previousAddressOptions = [];
                        this.selectedPreviousAddress = '';  
                    } 
                     //console.log('this.previousAddressOptions',this.previousAddressOptions);
            })
            .catch(error => {
                console.error('Error fetching address:', error);
            });
        }
        
    } 

    handleCurrentAddressSelection(event) {
        this.selectedCurrentAddress = event.target.dataset.value;
        this.showCurrentAddress = false;
        fetchFullAddress({ selectedAddress: this.selectedCurrentAddress })
        .then(result => {
                // Handle the response data
                // this.addressLine1 = result.Result.RawAddress.ThoroughfareName + ' ' + result.Result.RawAddress.ThoroughfareDesc + ' '  + result.Result.RawAddress.BuildingName + ' ' + result.Result.RawAddress.DependentLocality;
                this.town = result.Result.RawAddress.Locality;
                this.postCode = result.Result.RawAddress.Postcode;

                let filteredAddress1 = "";
                let filteredAddress2 = "";

                for (let i = 0; i < result.Result.Address.Lines.length; i++) {
                    const line = result.Result.Address.Lines[i];
                     //console.log('line',line);
                    const trimmedLine = line.trim(); // Trim leading/trailing spaces
                     //console.log('trimmedLine',trimmedLine);

                    if (trimmedLine && trimmedLine !== result.Result.RawAddress.Locality && trimmedLine.replace(/\s+/g, "") !== result.Result.RawAddress.Postcode.replace(/\s+/g, "")) {
                        if (i === 0) {
                            filteredAddress1 = trimmedLine;
                        } else {
                            filteredAddress2 += trimmedLine + ", ";
                        }
                    }
                }

                filteredAddress2 = filteredAddress2.slice(0, -2);
                this.country = 'United Kingdom';

                this.addressLine1 = filteredAddress1;
                this.addressLine2 = filteredAddress2;
                this.collectAddressDetails = {
                    ...this.collectAddressDetails, // Keep existing properties
                    addressLine1: this.addressLine1,
                    addressLine2: this.addressLine2,
                    town: this.town,
                    postCode: this.postCode,
                    country: this.country
                  };
                 //console.log('this.addressLine1',this.addressLine1);

                
                 //console.log('Response Full Address:', result.Result);
                
        })
        .catch(error => {
            console.error('Error fetching Full address :', error);
        });

         //console.log('selectedCurrentAddress@@@',this.selectedCurrentAddress);
      }
      handlePreviousAddressSelection(event) {
        this.selectedPreviousAddress = event.target.dataset.value;
         //console.log('this.selectedPreviousAddress',this.selectedPreviousAddress);
        this.showPreviousAddress = false;
        fetchFullAddress({ selectedAddress: this.selectedPreviousAddress })
        .then(result => {
             //console.log('result.Result',result.Result);
                // Handle the response data
                // this.addressLine1 = result.Result.RawAddress.ThoroughfareName + ' ' + result.Result.RawAddress.ThoroughfareDesc + ' '  + result.Result.RawAddress.BuildingName + ' ' + result.Result.RawAddress.DependentLocality;
                this.previousTown = result.Result.RawAddress.Locality;
                this.previousPostCode = result.Result.RawAddress.Postcode;

                let filteredAddress1 = "";
                let filteredAddress2 = "";

                for (let i = 0; i < result.Result.Address.Lines.length; i++) {
                    const line = result.Result.Address.Lines[i];
                     //console.log('line',line);
                    const trimmedLine = line.trim(); // Trim leading/trailing spaces
                     //console.log('trimmedLine',trimmedLine);

                    if (trimmedLine && trimmedLine !== result.Result.RawAddress.Locality && trimmedLine.replace(/\s+/g, "") !== result.Result.RawAddress.Postcode.replace(/\s+/g, "")) {
                        if (i === 0) {
                            filteredAddress1 = trimmedLine;
                        } else {
                            filteredAddress2 += trimmedLine + ", ";
                        }
                    }
                }

                filteredAddress2 = filteredAddress2.slice(0, -2);
                this.previousCountry = 'United Kingdom';

                this.previousAddressLine1 = filteredAddress1;
                this.previousAddressLine2 = filteredAddress2;
                this.collectAddressDetails = {
                    ...this.collectAddressDetails, // Keep existing properties
                    previousAddressLine1: this.previousAddressLine1,
                    previousAddressLine2: this.previousAddressLine2,
                    previousTown: this.previousTown,
                    previousPostCode: this.previousPostCode,
                    previousCountry: this.previousCountry
                  };
                 //console.log('this.previousAddressLine1',this.previousAddressLine1);

                
                 //console.log('Response Full Address:', result.Result);
                
        })
        .catch(error => {
            console.error('Error fetching Full address :', error);
        });

      }

      onchangeEmergencyContactDetails(event){
        let name = event.target.name;
        let value = event.target.value.trim();

        if (name === 'EmergencyContactNumber') {
            let phoneNum = event.target.value.trim();
            // Remove leading '0' from the phone number if it starts with '+44 ' followed by '0'
            if ( phoneNum.charAt(3) === '0') {
                phoneNum = '+44' + phoneNum.slice(4).replace(/\s/g, ''); // Remove spaces and '0'
                 //console.log('OUTPUTphoneNum: ',phoneNum);
            }
            this.collectEmergancyContactDetails[name] = phoneNum;
            
      
            
        } else {
            this.collectEmergancyContactDetails[name] = value;
        }
        
        
         //console.log('this.collectEmergancyContactDetails',this.collectEmergancyContactDetails);
    }
    onchangeGovtGatewayDetails(event){
        let name = event.target.name;
        let value = event.target.value.trim();
        if(name == 'uniqueTaxRefNumber')
        {
            this.isUTREntryDisabled = value == 'Yes' ? false : true;
        }
        if(name == 'VATNumber')
        {
            this.isVATEntryDisabled = value == 'Yes' ? false : true;
        }
        if(name == 'KnowGovtGatewayDetails')
        {
            this.isGovDetDisabled = value == 'Yes' ? false : true;
        }
        // if (name == 'VATNumberEntry') {
        //     const pattern = /^[A-Za-z]{2}\d{9}$/;

        //     if (!pattern.test(value)) {
        //         event.target.setCustomValidity("VAT Number must be in the format: GB999999973");
        //     } else {
        //         event.target.setCustomValidity(""); // Reset custom validity message
        //     }
        // }
        this.collectGovtGatewayDetails[event.target.name] = event.target.value;
         //console.log('this.collectGovtGatewayDetails',this.collectGovtGatewayDetails);
    }
    
    onchangeBankDetails(event){
        
        this.collectBankDetails[event.target.name] = event.target.value.trim();
    }


    onChangeForm64Details(event){
         //console.log('event.target.name-->>', event.target.name);
         //console.log('event.target.value-->>', event.target.value);
        if (event.target.name === 'citi_Immi_status'){
            if(event.target.value == 'EU/EEA/Swiss Citizen'){
                this.citizenshipIsEEU = true;
                this.isRTWDoc = false;
                this.showFileUploadCombo = false;
                this.showAccessCode = false;
                this.showRTWExpiryDate = false;
                
            }else{
                this.citizenshipIsEEU = false;
                this.isRTWDoc = true;
                this.showFileUploadCombo = false;
                this.showAccessCode = false;
                let citiImmiStatus = event.target.value;
                this.rtw_option =  this.allowedRTWOptions[citiImmiStatus];
                //this.showRTWExpiryDate = false;
            }
            // //console.log('this.rtw_option==> ', this.rtw_option);
        }
        if(event.target.name === 'rtwDoc'){
            if(event.target.value == 'British passport'){
                this.selectedRTWOption = 'Passport';
                this.showRTWExpiryDate = true;
            }else if(event.target.value == 'British Birth or Adoption Certificate'){
                this.selectedRTWOption = 'Adoption';
                this.showRTWExpiryDate = false;
            }else if(event.target.value == 'Naturalisation'){
                this.selectedRTWOption = 'Naturalisation';
                this.showRTWExpiryDate = false;
            }else if(event.target.value == 'Work Visa'){
                this.selectedRTWOption = 'Visa';
                this.showRTWExpiryDate = true;
            }else if(event.target.value == 'Work Permit'){
                this.selectedRTWOption = 'Permit';
                this.showRTWExpiryDate = true;
            }else if(event.target.value == 'Other'){
                this.selectedRTWOption = 'Other';
                this.showRTWExpiryDate = true;
            }
            this.showFileUploadCombo = true;
             //console.log('this.selectedRTWOption', this.selectedRTWOption);
        }
        if(event.target.name === 'biometricEvidence'){
            if(event.target.value == 'Yes'){
                this.showFileUploadCombo = true;
                this.showAccessCode = false;
                this.selectedRTWOption = 'Biometric';
            }
            else{
                this.showFileUploadCombo = false;
                this.showAccessCode = true;
            }
        }
        if (event.target.name == 'accessCode') {
            let accessCodePattern = /^[A-Z0-9]*$/;
            let accessCodeValue = event.target.value;
            let errorMessage = '';
            if (!accessCodePattern.test(accessCodeValue)) {
                errorMessage = 'Access code must be alphanumeric.';
            }
            if (accessCodeValue.length < 9 || accessCodeValue.length > 9) {
                errorMessage = 'Access code must has 9 characters.';
            }
            if(accessCodeValue.length == 9 ){
                let plainDigitsPattern = /^\d{9}$/;
                let plainAlphabetsPattern = /^[A-Z]{9}$/;
    
                if (plainDigitsPattern.test(accessCodeValue) || plainAlphabetsPattern.test(accessCodeValue)) {
                    //errorMessage = 'Access code cannot be all digits or all alphabets.';
                    errorMessage = 'Access code must be alphanumeric.';
                }
            }
            
            console.log('errorMessage-->>',errorMessage);
            event.target.setCustomValidity(errorMessage);
            event.target.reportValidity();
        }
        if(event.target.type == 'date'){  
            if (event.target.name == 'dateOfEntry') {
                const selectedDate = new Date(event.target.value);
                const minDate = new Date();
                if (selectedDate > minDate) {
                    event.target.setCustomValidity("Not allowing future date.");
                } else {
                    event.target.setCustomValidity("");
                    this.collectLicenseDetails[event.target.name] = event.target.value.trim();
                }
                event.target.reportValidity();
            }
            console.log('event.target.name>>', event.target.name);
            if(event.target.name == 'expiryDate'){
                console.log();
                const selectedDate = new Date(event.target.value);
                const minDate = new Date() ;
                console.log('minDate>>',  minDate);
                console.log('selectedDate>>',  selectedDate);
                console.log('Condition>>', selectedDate < minDate);
                minDate.setHours(0, 0, 0, 0); 
                if (selectedDate < minDate) {
                    event.target.setCustomValidity("Past date is not allowed.");
                } else {
                    event.target.setCustomValidity("");
                    this.collectLicenseDetails[event.target.name] = event.target.value.trim();
                }
                event.target.reportValidity();
            }
        } 
         //console.log('this.rtw_option-->>', this.rtw_option);
        this.collectForm64Details[event.target.name] = event.target.value.trim();
    }
    
    onChangeLicenseDetails(event){
        const regex = /^[A-Z0-9]+$/;
        console.log('event.target.name-->>', event.target.name);
        if (event.target.type == 'checkbox') {
            // Handle checkbox inputs
            const selectedValues = [];
            this.template.querySelectorAll('.cBox').forEach(checkbox => {
                if (checkbox.checked) {
                    selectedValues.push(checkbox.value);
                }
            });
            this.collectLicenseDetails['licenseCategory'] = selectedValues.join(';');
        }
        else if (event.target.name == 'licenseNumber') {
            let licenseNumberPattern = /^[A-Z0-9]*$/;
            let licenseNumber = event.target.value;
            let errorMessage = '';
            if (!licenseNumberPattern.test(licenseNumber)) {
                errorMessage = 'Licence number must be alphanumeric.';
            }else{
                errorMessage = '';
            }

            if (licenseNumber.length < 16 || licenseNumber.length > 18) {
                errorMessage = 'Licence number must be between 16 and 18 characters.';
            }else{
                errorMessage = '';
            }

            if(errorMessage == '' || errorMessage == null || errorMessage == undefined){
                this.collectLicenseDetails['licenseNumber'] = event.target.value.trim();
            }
            
            console.log('errorMessage-->>',errorMessage);
            event.target.setCustomValidity(errorMessage);
            event.target.reportValidity();
            
            
            
        }
        else{
            this.collectLicenseDetails[event.target.name] = event.target.value.trim();
        }
        
        
        
    }

    async callConfirmBasicDetails(){
        let allFieldsValid = true;

        const inputFields = this.template.querySelectorAll('.confirmFirstName,.confirmLastName,.confirmEmail,.confirmPhone,.confirmPreferredLanguage');

        inputFields.forEach(inputField => {
            // const value = inputField.value.trim(); // Remove leading and trailing spaces
            let value = inputField.value;
        
            // Exclude "nationality" field from trimming
            if (!inputField.classList.contains('confirmPreferredLanguage')) {
                value = value.trim(); // Remove leading and trailing spaces
            }
            inputField.value = value; // Update the input value without leading and trailing spaces
            inputField.reportValidity(); // Report validity including the trimmed value
            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus(); // Set focus on the first invalid input field
            }

        });
        if (allFieldsValid) 
        {
            this.collectDetails['lastConfirmStage'] = 'Basic Details';
            this.collectDetails['confirmBasicDetails']=this.collectBasicDetails;
            await  this.updateConfirmDetails();
            if(!this.isError) {
                this.confirmBasicDetailsPage = false;
                this.confirmAddressDetailsPage = true;
            }else {
                this.showToast('Error', this.updateErrorMessage, 'error');
            }
        }
    }

       async callConfirmAddressDetails(){
            // const isIsuredCorrect = [...this.template.querySelectorAll('.insuranceNumber,.dateOfBirth,.nationality,.address2Valid,.address1Valid,.townValid,.countryValid,.postCodeValid,.dateSCMoved,.previousAddressLine1,.previousAddressLine2,.previousTown,.previousCountry,.previousPostCode')]
            // .reduce((validSoFar, inputField) => {
            //     inputField.reportValidity();
            //     if (!inputField.checkValidity()) {
            //         inputField.focus(); // Set focus on the first invalid input field
            //     }
            //     return validSoFar && inputField.checkValidity();
            // }, true);

            let allFieldsValid = true;

        const inputFields = this.template.querySelectorAll('.insuranceNumber,.dateOfBirth,.nationality,.address2Valid,.address1Valid,.townValid,.countryValid,.postCodeValid,.dateSCMoved,.previousAddressLine1,.previousAddressLine2,.previousTown,.previousCountry,.previousPostCode');

        inputFields.forEach(inputField => {
            // const value = inputField.value.trim(); // Remove leading and trailing spaces
            let value = inputField.value;
            // Exclude "nationality" field from trimming
            if (!inputField.classList.contains('nationality')) {
                value = value.trim(); // Remove leading and trailing spaces
            }
            inputField.value = value; // Update the input value without leading and trailing spaces
            inputField.reportValidity(); // Report validity including the trimmed value
            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus(); // Set focus on the first invalid input field
            }

        });

            
            if (allFieldsValid) 
            {
                this.collectDetails['lastConfirmStage'] = 'Address Details';
                
                this.collectDetails['confirmAddressDetails']=this.collectAddressDetails;
                console.log('OUTPUT : ',this.isError);
                await  this.updateConfirmDetails();
                console.log('OUTPUT : ',this.isError);
                if(!this.isError) {
                    this.confirmAddressDetailsPage = false;
                    this.confirmEmergencyContactpage = true;
                }else {
                    this.showToast('Error', this.updateErrorMessage, 'error');
                }
            }
        }
    
    async callConfirmEmergencyContactDetails(){
        
        let allFieldsValid = true;

        const inputFields = this.template.querySelectorAll('.EmergencyContactName,.EmergencyContactRelation,.EmergencyContactNumber');

        inputFields.forEach(inputField => {
            const value = inputField.value.trim(); // Remove leading and trailing spaces
            inputField.value = value; // Update the input value without leading and trailing spaces
            inputField.reportValidity(); // Report validity including the trimmed value
            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus(); // Set focus on the first invalid input field
            }

            if (inputField.name === 'EmergencyContactNumber') {
                const phoneNum = value.trim();
                if (phoneNum === '+44') {
                    // Set custom validity message for invalid phone format
                    inputField.setCustomValidity('Please Confirm Phone Number');
                    inputField.reportValidity(); // Report the custom validity
                    allFieldsValid = false; // Set allFieldsValid to false as the phone number is invalid
                } else {
                    // Reset custom validity message if phone number is valid
                    inputField.setCustomValidity('');
                }
            }

        });

        if (allFieldsValid) 
        {
            this.collectDetails['lastConfirmStage'] = 'Emergency Contact';
            
            this.collectDetails['confirmEmergancyContactDetails']=this.collectEmergancyContactDetails;
            await this.updateConfirmDetails();
            if(!this.isError) {
                this.confirmEmergencyContactpage = false;
            this.confirmGovtGatewayDetailspage = true;
            }else {
                this.showToast('Error', this.updateErrorMessage, 'error');
            }
        }
    }
    async callConfirmGovtGatewayDetails(){
        
        let allFieldsValid = true;

        const inputFields = this.template.querySelectorAll('.URTNumberEntry,.VATNumberEntry,.govtGatewayUsername,.govtGatewayPassword');

        inputFields.forEach(inputField => {
            const value = inputField.value.trim(); // Remove leading and trailing spaces
            inputField.value = value; // Update the input value without leading and trailing spaces
            inputField.reportValidity(); // Report validity including the trimmed value
            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus(); // Set focus on the first invalid input field
            }
        });

        if (allFieldsValid) 
        {
            this.collectDetails['lastConfirmStage'] = 'GovtGateway Details';
            
            this.collectDetails['confirmGovtGatewayDetails']=this.collectGovtGatewayDetails;
            await this.updateConfirmDetails();
            if(!this.isError) {
                this.confirmGovtGatewayDetailspage = false;
                this.confirmVideoDetailsPage = true;
            }else {
                this.showToast('Error', this.updateErrorMessage, 'error');
            }
        }
    }
    async callConfirmVideo(){
        this.collectDetails['lastConfirmStage'] = 'Video';
        
        await this.updateConfirmDetails();
        if(!this.isError) {
            this.confirmVideoDetailsPage = false;
            this.confirmServicePlanDetailsPage = true;   
        }else {
            this.showToast('Error', this.updateErrorMessage, 'error');
        }
    }

    async callConfirmServicePlan(event){
        if (event.target.dataset.id == 'IdontKnow') {
            this.collectDetails['selectedProduct'] = '';
            this.isTermcondition = false;
        }else {
            const buttonId = event.target.dataset.id;
             //console.log('Button clicked:', buttonId);
            this.collectDetails['selectedProduct'] = buttonId;
            this.isTermcondition = true;
        }
        
        this.collectDetails['lastConfirmStage'] = 'Service Plan';
        
        
        
       await this.updateConfirmDetails();
       if(!this.isError) {
            this.confirmServicePlanDetailsPage = false;
            if (this.collectGovtGatewayDetails['uniqueTaxRefNumber'] == 'Yes') {
                this.confirmAddOnServicePlan = true;
            }else {
                if (this.isTermcondition) {
                    this.confirmServiceTermsDetailsPage = true;
                }else {
                //this.confirmForm64Page = true;
                this.confirmProfilePicture = true;
                    //this.confirmBankDetailsPage = true;
                }
            
            }
        }else {
            this.showToast('Error', this.updateErrorMessage, 'error');
        }
    }

    async callConfirmServicePlanAddOn(event){
        if (event.target.dataset.id == 'withoutVAT') {
            this.collectDetails['selectedAddOnProduct'] = '';
        }else {
            const buttonId = event.target.dataset.id;
             //console.log('Button clicked:Add On', buttonId);
            this.collectDetails['selectedAddOnProduct'] = buttonId;
        }
        
        // this.collectDetails['lastConfirmStage'] = 'Service Plan';
        
        
        this.collectDetails['lastConfirmStage'] = 'Service AddOn Plan';
        
        await this.updateConfirmDetails();
        if(!this.isError) {
            this.confirmAddOnServicePlan = false;
            //console.log('this.isTermcondition',this.isTermcondition);
            if (this.isTermcondition) {
                this.confirmServiceTermsDetailsPage = true;
            }else {
                //this.confirmForm64Page = true;
                this.confirmProfilePicture = true;
                // this.confirmBankDetailsPage = true;
            }
        }else {
            this.showToast('Error', this.updateErrorMessage, 'error');
        }
    }
    async callConfirmServiceTerms(){
        this.collectDetails['lastConfirmStage'] = 'Service Terms';
        
        await this.updateConfirmDetails();
        if(!this.isError) {
            this.confirmServiceTermsDetailsPage = false;
            //this.confirmForm64Page = true;
            this.confirmProfilePicture = true;
            //this.confirmBankDetailsPage = true;
        }else {
            this.showToast('Error', this.updateErrorMessage, 'error');
        }
    }   

    async callConfirmProfilePicture(){
        
         //console.log(' this.profileFiles.length-->', this.profileFiles.length);
        if(this.profileFiles.length === 0){
            this.fileErrorMessage = true;
        }else{
            this.fileErrorMessage = false;
            this.collectDetails['lastConfirmStage'] = 'Profile Picture';
            
            this.fileErrorMessage = false;
            await this.updateConfirmDetails();
            if(!this.isError) {
                this.confirmProfilePicture = false;
                this.confirmForm64Page = true;
            }else {
                this.showToast('Error', this.updateErrorMessage, 'error');
            }
             //console.log(' this.profileFlag-->', this.profileFlag);
             //console.log('profileFiles>>',this.profileFiles);
            const dataList = this.profileFiles.map(image => image.url);
             //console.log('dataList>>',this.profileFiles);
             //console.log('dataList[0]>>',this.profileFiles[0]);
            saveProfilePhoto({ recordId: this.recordId, base64Data: this.profileFiles[0].base64Data, contentType: this.profileFiles[0].fileType })
                .then(() => {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: 'Profile uploaded successfully.',
                            variant: 'success'
                        })
                    );
                })
                .catch(error => {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: 'Error uploading profile: ' + error.body.message,
                            variant: 'error'
                        })
                    );
                });
        }
    }

    async callConfirmForm64(){
        

        let allFieldsValid = true;
        const inputFields = this.template.querySelectorAll('.dateOfEntry,.accessCode,.settledStatus,.rtwDoc,.citi_Immi_status,.expiryDate');
        inputFields.forEach(inputField => {
            // const value = inputField.value.trim(); // Remove leading and trailing spaces
            let value = inputField.value;
            // Exclude "nationality" field from trimming
            if (!inputField.classList.contains('citi_Immi_status') && !inputField.classList.contains('rtwDoc') && !inputField.classList.contains('settledStatus')) {
                value = value.trim(); // Remove leading and trailing spaces
            }
            inputField.value = value; // Update the input value without leading and trailing spaces
            inputField.reportValidity(); // Report validity including the trimmed value
            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus(); // Set focus on the first invalid input field
            }

        });

        // Validate radio group
        let radioGrpValue;
         //console.log('this.citizenshipIsEEU-->',this.citizenshipIsEEU);
        if(this.citizenshipIsEEU){
            const radioGroup = this.template.querySelector('.biometricEvidence');
             //console.log('radioGroup-->',radioGroup);
             //console.log('radioGroup.value-->',radioGroup.value);
            radioGrpValue = radioGroup.value;
            if(radioGroup.value === '' || radioGroup.value === undefined ){
                this.showBioEviError = true;
            }
            else{
                this.showBioEviError = false;
            }
        }else{
            this.showBioEviError = false;
        }
        

        
         //console.log('this.frontDocFiles-->',this.frontDocFiles);
         //console.log('this.backDocFiles-->',this.backDocFiles);
         //console.log('this.frontDocFiles.len-->',this.frontDocFiles.length);
         //console.log('this.backDocFiles.len-->',this.backDocFiles.length);

        // Check if all values in confirmRightToWorkDetails are not null or empty
        // if ((!this.uploadFileFlag && !this.capturedFileFlag )  && this.showFileUploadCombo) {
       
        if(this.frontDocFiles.length == 0 || this.backDocFiles.length == 0){
            this.fileErrorMessage = true;
           // this.isProfileUploadOpned = true;
         }else {
            this.fileErrorMessage = false;
           
         }

        
         //console.log(' this.fileErrorMessage-->', this.fileErrorMessage);
         //console.log(' allFieldsValid-->', allFieldsValid);
         //console.log(' this.showBioEviError-->', this.showBioEviError);
         //console.log(' citizenshipIsEEU-->', this.citizenshipIsEEU);
         //console.log(' Condition-->', allFieldsValid && !this.fileErrorMessage && !this.showBioEviError);

        let confirmSuccess = false;

        if (allFieldsValid && !this.showBioEviError) {
            if (this.citizenshipIsEEU) {
                if ((radioGrpValue === 'Yes' && !this.fileErrorMessage) || radioGrpValue === 'No') {
                    confirmSuccess = true;
                }
            } else {
                if (!this.fileErrorMessage) {
                    confirmSuccess = true;
                }
            }
        }
       
        //if ( allFieldsValid && !this.fileErrorMessage && !this.showBioEviError) {
        if ( confirmSuccess == true) {
             //console.log(' this.collectForm64Details-->', this.collectForm64Details);
            this.collectDetails['lastConfirmStage'] = 'Right To Work';
            this.collectDetails['confirmRightToWorkDetails']=this.collectForm64Details;
            
            await this.updateConfirmDetails();
            if(!this.isError) {
                this.confirmForm64Page = false;
                //this.fileErrorMessage = false;
                
                
                //this.confirmBankDetailsPage = true;
                this.confirmDrivingLicensePage = true;
            }else {
                this.showToast('Error', this.updateErrorMessage, 'error');
            }
              //console.log(' Data Updated-->');
            //this.capturedFileFlag = false;
            //this.uploadFileFlag = false;   
            //this.uploadType = 'None';
            //this.fileUploadType = '';

             //console.log(' this.fileErrorMessage-->', this.fileErrorMessage);
            if(this.fileErrorMessage == false){
                this.uploadAllFiles();
                // this.uploadFiles = [...this.frontDocFiles, ...this.backDocFiles];
                //  //console.log(' this.uploadFiles-->', this.uploadFiles);
                // this.handleUpload()
                //     .then(() => {
                //          //console.log('Files uploaded successfully');
                //         this.dispatchEvent(
                //             new ShowToastEvent({
                //                 title: 'Success',
                //                 message: 'Images uploaded successfully.',
                //                 variant: 'success'
                //             })
                //         );
                //     })
                //     .catch((error) => {
                //         console.error('Error uploading files:', error.body.message);
                //         this.dispatchEvent(
                //             new ShowToastEvent({
                //                 title: 'Error',
                //                 message: 'Error uploading images: ' + error.body.message,
                //                 variant: 'error'
                //             })
                //         );
                //     });
            }
            // if(this.capturedFileFlag){
            //     const imageDataList = this.capturedFiles.map(image => image.url);
            //      //console.log('imageDataList',imageDataList);
            //     uploadImages({ recordId: this.recordId, imageDataList: imageDataList })
            //         .then(() => {
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Success',
            //                     message: 'Images uploaded successfully.',
            //                     variant: 'success'
            //                 })
            //             );
            //         })
            //         .catch(error => {
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Error',
            //                     message: 'Error uploading images: ' + error.body.message,
            //                     variant: 'error'
            //                 })
            //             );
            //         });
            // }
            //  //console.log(' this.profileFlag-->', this.profileFlag);
            // if(this.profileFlag){
            //      //console.log('profileFiles>>',this.profileFiles);
            //     const dataList = this.profileFiles.map(image => image.url);
            //      //console.log('dataList>>',this.profileFiles);
            //      //console.log('dataList[0]>>',this.profileFiles[0]);
            //     saveProfilePhoto({ recordId: this.recordId, base64Data: this.profileFiles[0].base64Data })
            //         .then(() => {
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Success',
            //                     message: 'Profile uploaded successfully.',
            //                     variant: 'success'
            //                 })
            //             );
            //         })
            //         .catch(error => {
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Error',
            //                     message: 'Error uploading profile: ' + error.body.message,
            //                     variant: 'error'
            //                 })
            //             );
            //         });
            // }
            //  //console.log(' this.uploadFileFlag-->', this.uploadFileFlag);
            // if(this.uploadFileFlag){
            //     this.handleUpload()
            //         .then(() => {
            //              //console.log('Files uploaded successfully');
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Success',
            //                     message: 'Images uploaded successfully.',
            //                     variant: 'success'
            //                 })
            //             );
            //         })
            //         .catch((error) => {
            //             console.error('Error uploading files:', error.body.message);
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Error',
            //                     message: 'Error uploading images: ' + error.body.message,
            //                     variant: 'error'
            //                 })
            //             );
            //         });
            // }
            if (childComp) {
                childComp.resetFiles();
            }
            
            
        } 
        
    }

    //uploadde file to save 
    handleUpload() {
        try {
             //console.log('this.recordId-->>',this.recordId);
            for (const file of this.uploadFiles) {
               
                let fileDocName = this.accountName + '_' +this.selectedRTWOption + ' '+  file.docType;
                 //console.log('fileDocName==> ', fileDocName);
                uploadFile({ parentId: this.recordId, fileName: fileDocName, base64Data: file.base64Data, contentType: file.fileType });
            }
            if(this.displayProfile.size > 0) {
                for (const file of this.displayProfile) {
                    uploadFile({ parentId: this.recordId, fileName: "Profile Picture", base64Data: file.base64Data, contentType: file.contentType });
                }
            }
            this.showToast('Success', 'Files Uploaded Successfully', 'success');
        } catch (error) {
            console.error('Error in handleUpload:', error.body.message);
        }
    }
    
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }

    // For Driving License
    async callConfirmDrivingLicense(){
        let errorFlag = false;
        let errorMsg = '';
       
        

        // Getting List From Child Comp.
        const childComp = this.template.querySelector('c-image-capture');

        

        let allFieldsValid = true;
        const inputFields = this.template.querySelectorAll('.licenseNumber,.pointOfLicense,.licenseExpiryDate,.typeOfLicense');
        inputFields.forEach(inputField => {
            // const value = inputField.value.trim(); // Remove leading and trailing spaces
            let value = inputField.value;
            // Exclude "nationality" field from trimming
            if (!inputField.classList.contains('typeOfLicense')) {
                value = value.trim(); // Remove leading and trailing spaces
            }
            inputField.value = value; // Update the input value without leading and trailing spaces
            inputField.reportValidity(); // Report validity including the trimmed value
            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus(); // Set focus on the first invalid input field
            }

        });

        // Checkbox Validation 
        const checkboxes = this.template.querySelectorAll('.licenseCategory');
        let isChecked = false;
         //console.log('checkboxes-->', checkboxes);
        // Check if any checkbox is checked
        checkboxes.forEach(checkbox => {
            // //console.log('checkbox-->', checkbox);
           //  //console.log('checkbox.checked-->', checkbox.checked);
            if (checkbox.checked) {
                isChecked = true;
            }
        });
         //console.log('isChecked-->', isChecked);
        // If none are checked, show error message
         //console.log('!isChecked-->', !isChecked);
        this.showCboxCategoryError = !isChecked;
         //console.log('this.showCboxCategoryError-->', this.showCboxCategoryError);

       
         //console.log('this.showCboxCategoryError- Confirm-->', this.showCboxCategoryError);
        // if (!this.uploadFileFlag && !this.capturedFileFlag) {
        //     this.fileErrorDLMessage = true;
        //  }else {
        //     this.fileErrorDLMessage = false;
 
        //  }
        if(this.frontDocFiles.length == 0 || this.backDocFiles.length == 0){
            this.fileErrorMessage = true;
           // this.isProfileUploadOpned = true;
         }else {
            this.fileErrorMessage = false;
           
         }
        // Check if all values in confirmRightToWorkDetails are not null or empty
        if ( allFieldsValid && !this.fileErrorMessage && !this.showCboxCategoryError) {
             //console.log('In IF -->');
            this.collectDetails['lastConfirmStage'] = 'Driving License';
            this.collectDetails['confirmDrivingLicenseDetails']=this.collectLicenseDetails;
            //this.confirmForm64Page = false;
            
            
            await this.updateConfirmDetails();
            if(!this.isError) {
                this.confirmBankDetailsPage = true;
                this.confirmDrivingLicensePage = false;
            }else {
                this.showToast('Error', this.updateErrorMessage, 'error');
            }

            if(this.fileErrorMessage == false){
                this.selectedRTWOption = 'DL';
                this.uploadAllFiles();
                
            }
            // if(this.capturedFileFlag){
            //     const imageDataList = this.capturedFiles.map(image => image.url);
            //      //console.log('imageDataList',imageDataList);
            //     uploadImages({ recordId: this.recordId, imageDataList: imageDataList })
            //         .then(() => {
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Success',
            //                     message: 'Images uploaded successfully.',
            //                     variant: 'success'
            //                 })
            //             );
            //         })
            //         .catch(error => {
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Error',
            //                     message: 'Error uploading images: ' + error.body.message,
            //                     variant: 'error'
            //                 })
            //             );
            //         });
            // }
            //  //console.log(' this.profileFlag-->', this.profileFlag);
            // if(this.profileFlag){
            //      //console.log('profileFiles>>',this.profileFiles);
            //     const dataList = this.profileFiles.map(image => image.url);
            //      //console.log('dataList>>',this.profileFiles);
            //      //console.log('dataList[0]>>',this.profileFiles[0]);
            //     saveProfilePhoto({ recordId: this.recordId, base64Data: this.profileFiles[0].base64Data })
            //         .then(() => {
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Success',
            //                     message: 'Profile uploaded successfully.',
            //                     variant: 'success'
            //                 })
            //             );
            //         })
            //         .catch(error => {
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Error',
            //                     message: 'Error uploading profile: ' + error.body.message,
            //                     variant: 'error'
            //                 })
            //             );
            //         });
            // }
            // if(this.uploadFileFlag){
            //     this.handleUpload()
            //         .then(() => {
            //              //console.log('Files uploaded successfully');
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Success',
            //                     message: 'Images uploaded successfully.',
            //                     variant: 'success'
            //                 })
            //             );
            //         })
            //         .catch((error) => {
            //             console.error('Error uploading files:', error.body.message);
            //             this.dispatchEvent(
            //                 new ShowToastEvent({
            //                     title: 'Error',
            //                     message: 'Error uploading images: ' + error.body.message,
            //                     variant: 'error'
            //                 })
            //             );
            //         });
            // }
            
            if (childComp) {
                childComp.resetFiles();
            }
            
        } 
    }

    uploadAllFiles(){
        this.uploadFiles = [...this.frontDocFiles, ...this.backDocFiles];
        this.backDocFiles = [];
        this.frontDocFiles = [];
         //console.log(' this.uploadFiles-->', this.uploadFiles);
        this.handleUpload()
            .then(() => {
                 //console.log('Files uploaded successfully');
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Images uploaded successfully.',
                        variant: 'success'
                    })
                );
            })
            .catch((error) => {
                console.error('Error uploading files:', error.body.message);
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: 'Error uploading images: ' + error.body.message,
                        variant: 'error'
                    })
                );
            });
    }

    async callConfirmBankDetails(){
        // const isIsuredCorrect = [...this.template.querySelectorAll('.accountNameValid,.accountNoValid,.sortCodeValid')]
        // .reduce((validSoFar, inputField) => {
        //     inputField.reportValidity();
        //     if (!inputField.checkValidity()) {
                
        //         inputField.focus(); // Set focus on the first invalid input field
        //     }
        //     return validSoFar && inputField.checkValidity();
        // }, true);

        let allFieldsValid = true;

        const inputFields = this.template.querySelectorAll('.accountNameValid,.accountNoValid,.sortCodeValid,.bankWithNameValid');

        inputFields.forEach(inputField => {
            const value = inputField.value.trim(); // Remove leading and trailing spaces
            inputField.value = value; // Update the input value without leading and trailing spaces
            inputField.reportValidity(); // Report validity including the trimmed value  

            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus(); // Set focus on the first invalid input field
            }
        });
        if (allFieldsValid) 
        {
            this.collectDetails['lastConfirmStage'] = 'Bank Details';
            
            
            this.collectDetails['confirmBankDetails']=this.collectBankDetails;
            // this.showCongratsImg = true;
            await this.updateConfirmDetails();
            if(!this.isError) {
                this.confirmBankDetailsPage = false; 
                this.congratulationsPage = true;
            }else {
                this.showToast('Error', this.updateErrorMessage, 'error');
            }
        }
    }
    

    onchangeConfirmSave(event) {
        this.collectDetails[event.target.name] = event.target.value.trim();
        let name = event.target.name;
        if(name == 'signOffersNews' || name == 'GDPRStatement'){
            this.collectDetails[event.target.name] = event.target.checked;   
        }
         //console.log('current collectDetails:-- ', this.collectDetails);
    }

    updateConfirmDetails(){
        this.spinner = true;
         //console.log('collectDetails:-- ', this.collectDetails);
        return updateDetails({outputMap:JSON.stringify(this.collectDetails)})
            .then((response) => {
                 //console.log('after Update response:--', response);
                this.spinner = false;
                this.isError = false;
                
            })
            .catch((error) => {
                 //console.log('Error:', error);
                this.spinner = false;
                console.log('Error: medssage', error.body.pageErrors[0].message);
                this.updateErrorMessage = error.body.pageErrors[0].message;
                this.isError = true;
            });
    }

    clickFrontBackUpload(event){
        this.isProfileUploadOpned = true;
        this.showImageCaptureModal = true;
        this.showFileUploadModal = true;
        this.showProfileUploadModal =false;
        this.isFileModuleError = false;
        this.fileModuleError = '';
        
    }
    clickProfileUpload(event){
        this.isProfileUploadOpned = true;
        this.showImageCaptureModal = false;
        this.showFileUploadModal = false;
        this.showProfileUploadModal =true;
        this.fileErrorMessage = false;

        
    }

    handleFileCancel(event){
         //console.log('this.uploadType1-->>', this.uploadType);
        this.uploadType = 'None';
         //console.log('this.uploadType2-->>', this.uploadType);
        this.isProfileUploadOpned = false;
        this.fileUploadType = '';
        
        

    }

    onChangeUploadType(event){
         //console.log('event.target.value-->>', event.target.value);
        this.isProfileUploadOpned = false;
        this.showImageCaptureModal = false;
        this.showFileUploadModal = false;
        this.showProfileUploadModal = false;

        if(event.target.value == 'Upload Profile'){
            this.isProfileUploadOpned = true;
            this.showImageCaptureModal = false;
            this.showFileUploadModal = false;
            this.showProfileUploadModal = true;
        }
        else if(event.target.value == 'Capture Image'){
            this.isProfileUploadOpned = true;
            this.showImageCaptureModal = true;
            this.showFileUploadModal = false;
            this.showProfileUploadModal = false;
        }
        else if(event.target.value == 'Upload File'){
            this.isProfileUploadOpned = true;
            this.showImageCaptureModal = false;
            this.showFileUploadModal = true;
            this.showProfileUploadModal = false;
        }
           
        
         //console.log('this.showImageCaptureModal-->>', this.showImageCaptureModal);
         //console.log('this.showFileUploadModal-->>', this.showFileUploadModal);
         //console.log('this.showProfileUploadModal-->>', this.showProfileUploadModal);
        this.uploadType = event.target.value;
         //console.log('this.uploadType-->>', this.uploadType);

    }

    handleFileChange(event) {
        const file = event.target.files[0];
         //console.log('file:', file);
         //console.log('file.size:', file.size);
         //console.log('Confition:', (file && file.size <= 2097152));
        if (file && file.size <= this.MAX_FILE_SIZE) { // Check file size under 5MB
            const reader = new FileReader();
             //console.log('reader:', reader);
            
           // let fileContents = reader.result.split(',')[1];
           //  //console.log('fileContents:', fileContents);
            reader.onload = () => {
                this.displayProfile = [{
                    name: file.name,
                    url: reader.result,
                    base64Data: reader.result.split(',')[1],
                    id: Date.now(),
                    contentType: file.type 
                    //fileContent: fileContents
                }];
                 //console.log('reader.result:', reader.result);
                 //console.log('this.displayProfile-Inside:', this.displayProfile);
            };
             //console.log('file- Inside:', file);
            reader.readAsDataURL(file);
        } else {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Profile photo must be under 5 MB',
                    variant: 'error'
                })
            );
        }
         //console.log('this.displayProfile:', this.displayProfile);
    }

    handleRemoveImage(event) {
        const imageName = event.target.dataset.imageName;
        this.displayProfile = [];
    }

    handleSaveProfileFiles(event){
        // Implement save functionality here
         //console.log('Saving profile files', this.displayProfile);
        this.uploadFileFlag = false;
        this.profileFlag = false;
        this.capturedFileFlag = false;
        


         // Getting List From Child Comp.
        const childComp = this.template.querySelector('c-image-capture');

         if (childComp) {
             // For Uploaded Files - Call the method on the child component to get the data
            //  const data = childComp.getUploadDocs();
            //  if (data) {
            //       //console.log('Upload Files Data from child component:', data.uploadFiles.length);
            //     if(data.uploadFiles.length > 0){
                     
            //           //console.log('Selected Files Data from child component:', data.uploadFiles);
            //          this.uploadFileFlag = true;
            //          this.uploadFiles = data.uploadFiles;
            //     }
            //  } else {
            //       //console.log('No data returned from child component');
            //  }
             //console.log('this.showProfileUploadModal-->', this.showProfileUploadModal);
            if (this.showProfileUploadModal){
                // ForProfile Files - Call the method on the child component to get the data 
                const profileData = childComp.getProfileDocs();
                 //console.log('profileData-->', profileData);
                if (profileData) {
                     //console.log('ProfilePicLen:', profileData.profileFiles.length);
                    if(profileData.profileFiles.length > 0){
                            
                         //console.log('ProfilePic:', profileData.profileFiles);
                        //this.profileFlag = true;
                        this.profileFiles = profileData.profileFiles;
                    }
                    else{
                        this.fileModuleError = 'Please Upload evidence';
                        this.isFileModuleError = true;
                        return;
                    }
                } else {
                     //console.log('No data returned from child component');
                }
            }
            else{
                const data = childComp.getUploadDocs();
                 //console.log('data-->',data);
                if (data) {

                        // if ((data.uploadFrontFiles.length === 0 && data.capturedFrontFiles.length === 0) ||
                        //     (data.uploadBackFiles.length === 0 && data.capturedBackFiles.length === 0)) {
                        //     this.fileModuleError = 'Please Upload the related Front & Back Files';
                        //     this.isFileModuleError = true;
                        //     return;
                        // }

                         //console.log('data.uploadFrontFiles.length:', data.uploadFrontFiles.length);
                         //console.log('data.capturedFrontFiles.length:', data.capturedFrontFiles.length);
                        if (data.uploadFrontFiles.length > 0 || data.capturedFrontFiles.length > 0) {
                            this.frontDocFiles = data.uploadFrontFiles.length > 0 ? data.uploadFrontFiles : data.capturedFrontFiles;
                        } else {
                            this.fileModuleError = 'Please Upload the related Front File';
                            this.isFileModuleError = true;
                            return;
                        }
            
                         //console.log('data.uploadBackFiles.length:', data.uploadBackFiles.length);
                         //console.log('data.capturedBackFiles.length:', data.capturedBackFiles.length);
                        if (data.uploadBackFiles.length > 0 || data.capturedBackFiles.length > 0) {
                            this.backDocFiles = data.uploadBackFiles.length > 0 ? data.uploadBackFiles : data.capturedBackFiles;
                        } else {
                            this.fileModuleError = 'Please Upload the related Back File';
                            this.isFileModuleError = true;
                            return;
                        }
            
                        
                         //console.log('this.fileModuleError:', this.fileModuleError);
                         //console.log('this.isFileModuleError:', this.isFileModuleError);
                } else {
                     console.log('No data returned from child component');
                }
            }
            

            
             
             /* -- UNUSED 020824 ----------------------------------------------------------------
             // For Captured File - Call the method on the child component to get the data
             const capturedData = childComp.getCapturedDocs();
              //console.log('capturedData:', capturedData.capturedFiles);
              //console.log('capturedData2:', capturedData.capturedFiles.length);
             if (capturedData) {
                  //console.log('Captured Files Data from child component:', capturedData.capturedFiles.length);
                if(capturedData.capturedFiles.length > 0){
                     
                      //console.log('Selected Files Data from child component:', capturedData.capturedFiles);
                     this.capturedFileFlag = true;
                     this.capturedFiles = capturedData.capturedFiles;
                }
             } else {
                  //console.log('No data returned from child component');
             }
             */
         } else {
              console.log('Child component not found');
         }
         
         this.isProfileUploadOpned = false;
         
    }

}