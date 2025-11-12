import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

import getUserContact from '@salesforce/apex/AccountMainContractorController.getUserContact';
import getMCandSCDetails from '@salesforce/apex/AccountMainContractorController.getMCandSCDetails';
import updateAccountClient from '@salesforce/apex/AccountMainContractorController.updateAccountClient';
import getMCDepotDetails from '@salesforce/apex/AccountMainContractorController.getMCDepotDetails';
import getEndUserMCDepotDetails from '@salesforce/apex/AccountMainContractorController.getEndUserMCDepotDetails';
import getRolePicklistValues from '@salesforce/apex/AccountMainContractorController.getRolePicklistValues';
import getRTWandDLfiles from '@salesforce/apex/AccountMainContractorController.getRTWandDLfiles';
import saveUplodededFiles from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';

import { CurrentPageReference } from 'lightning/navigation';

import USER_ID from "@salesforce/user/Id";
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import ON_BOARDING_ICONS from '@salesforce/resourceUrl/onBoardingIcons';

export default class GConnectOnboardingTracker extends NavigationMixin(LightningElement) {
    
    @api recordId;
    @track data = [];
    @track originalData = [];

    @track fileUploadIcon = `${HEADER_ICONS}/HeaderIcons/FileUpload.png`;
    @track ascDscIcon = `${HEADER_ICONS}/HeaderIcons/AscDsc.png`;
    @track recordMenuIcon = `${HEADER_ICONS}/HeaderIcons/RecordMenu.png`;
    @track editIcon = `${HEADER_ICONS}/HeaderIcons/Edit.png`;

    // Onboarding Task Icons
    @track toxicDarkGrey = `${ON_BOARDING_ICONS}/onBoardingIcons/Dark_Grey_Toxicology.png`;
    @track toxicYellow = `${ON_BOARDING_ICONS}/onBoardingIcons/Yellow_Toxicology.png`;
    @track toxicGreen = `${ON_BOARDING_ICONS}/onBoardingIcons/Green_Toxicology.png`;
    @track toxicRed = `${ON_BOARDING_ICONS}/onBoardingIcons/Dark_Red_Toxicology.png`;

    @track backCheckDarkGrey = `${ON_BOARDING_ICONS}/onBoardingIcons/Dark_Grey_Background_check.png`;
    @track backCheckYellow = `${ON_BOARDING_ICONS}/onBoardingIcons/Yellow_Background_check.png`;
    @track backCheckGreen = `${ON_BOARDING_ICONS}/onBoardingIcons/Green_Background_check.png`;
    @track backCheckRed = `${ON_BOARDING_ICONS}/onBoardingIcons/Dark_Red_Background_check.png`;

    @track licenceLightGrey = `${ON_BOARDING_ICONS}/onBoardingIcons/Light_Driving_Licence.png`;
    @track licencekYellow = `${ON_BOARDING_ICONS}/onBoardingIcons/Yellow_Driving_Licence.png`;
    @track licenceGreen = `${ON_BOARDING_ICONS}/onBoardingIcons/Green_Driving_Licence.png`;
    @track licenceLightRed = `${ON_BOARDING_ICONS}/onBoardingIcons/Light_Red_Driving_Licence.png`;
    @track licenceRed = `${ON_BOARDING_ICONS}/onBoardingIcons/Dark_Red_Driving_Licence.png`;

    @track rtwLightGrey = `${ON_BOARDING_ICONS}/onBoardingIcons/Light_Grey_Right_to_work.png`;
    @track rtwYellow = `${ON_BOARDING_ICONS}/onBoardingIcons/Yellow_Right_to_work.png`;
    @track rtwGreen = `${ON_BOARDING_ICONS}/onBoardingIcons/Green_Right_to_work.png`;
    @track rtwLightRed = `${ON_BOARDING_ICONS}/onBoardingIcons/Light_Red_Right_to_work.png`;
    @track rtwRed = `${ON_BOARDING_ICONS}/onBoardingIcons/Dark_Red_Right_to_work.png`;

    @track signedLightGrey = `${ON_BOARDING_ICONS}/onBoardingIcons/Light_Grey_Contracts_Signed.png`;
    @track signedYellow = `${ON_BOARDING_ICONS}/onBoardingIcons/Yellow_Contracts_Signed.png`;
    @track signedGreen = `${ON_BOARDING_ICONS}/onBoardingIcons/Green_Contracts_Signed.png`;

    @track completeLightGrey = `${ON_BOARDING_ICONS}/onBoardingIcons/Light_Grey_Onboarding_Complate.png`;
    @track completeYellow = `${ON_BOARDING_ICONS}/onBoardingIcons/Yellow_Onboarding_Complate.png`;
    @track completeGreen = `${ON_BOARDING_ICONS}/onBoardingIcons/Green_Onboarding_Complate.png`;


    @track collectDetails = {};
    @track depotList = [];
    @track depotOptions = [];
    @track relatedDepotOptions = [];
    @track selectedDepotName;
    @track roleOptions = [];
    @track error;
    @track contactId;
    selectedTabLabel;
    isOnboardingActive = true;
    @track visibleNewContractorModal = false;
    @track isBackgroundCheckModelOpen = false;
    @track isToxicologyModelOpen = false;
    @track isContractsModelOpen = false;
    @track isEvidenceCompleteModelOpen = false;
    @track siteNameOption = [];
    @track isToxicCheck = false;
    @track isContractsCheck = false;
    @track isEvidenceComplete = false;
    @track selectedContractor = {};
    @track selectedContractorId;
    @track visibleUploadSection = false;
    @track backGroundCheckVar = null;
    @track toxicologyCheckVar = null;

    @track parsedResultForDepot = [];
    SelectEndUser;
    selectDepot;
    selectedRole;
    @track currentIndex;
    @track isIncidentModalOpen = false;
    @track isConfirmModalOpen = false;
    @track confirmAction = null;
    @track scStatusList = ['Onboarding', 'Onboarding Initiated', 'Contracts Pending', 'Contracts Sent', 'Documents Completed'];

    @track selectedDriverId;
    @track openDisengageConfirm = false;
    @track uploadSectionName;
    @track sectionTitle;
    @track isToxicologyColumn = false;
    @track isBackgroundCheckColumn = false

    @track SearchName;
    @track selectedValueEndUser;
    @track selectedValueDepot;
    @track selectedValueRole;

    @track globalSearchValue = null;

    // RTW and DL Button ------
    @track isRightToWorkModalOpen = false;
    @track rtwNoDataSectionModal = false;
    @track isDrivingLicenseModelOpen = false;
    @track dlNoDataSectionModal = false;
    @track isFileModuleError = false;
    @track fileModuleError = '';
    @track rightToWorkEditOpen = false;
    @track drivingLicenseEditOpen = false;

    @track selectedContractorName;

    @track hideValidateContent = false;
    @track showExpiredError = false

    @track hideDLValidateContent = false;
    @track showDLExpiredError = false; 

    @track imageLoading = true;
    @track imagesNotAvailable = false;
    @track imagesAvailable = false;

    @track showFileUploadButton =false;
    @track selectedOption;
    @track fileErrorMessage = false;

    @track isFileUploadOpned = false;
    @track showImageCaptureModal = false;
    @track showFileUploadModal = false;
    @track showProfileUploadModal = false;

    @track frontDocFiles = [];
    @track backDocFiles = [];
    @track uploadFiles = [];

    @track isDLVerfiedCheck = false;
    @track verifiedDLName = null;

    @track isRTWVerfiedCheck = false;
    @track verifiedRTWName = null;

    @track showValidateError = false;
    @track showDLValidateError = false;

    @track currentPage = 1;
    @track recordsPerPage = 25;

    @track licenseTypes_option = [];
    @track licenseCategory_option = [];
    @track applyLicenseNumberValidation = false;
    @track recordBasedLicenseCategory = [];

    @track showFrontBackRadioBtn = true;

    @track noRecordFound = false;

    @wire(CurrentPageReference)
    getPageParameters(currentPageReference) {
        if (currentPageReference) {
            if(this.originalData != null){
                this.data = [...this.originalData];
            }
            this.globalSearchValue = currentPageReference.state.name;
             
            if(this.globalSearchValue != null && this.data != null){
                this.data = this.data.filter(contractor => {
                    const nameMatch = !this.globalSearchValue.toLowerCase() || contractor.Client_Name__c.toLowerCase().includes(this.globalSearchValue.toLowerCase());
                    return nameMatch;
                });
            }
        }
    }

    @wire(getMultiplePicklistValues, { objectName: 'Account', fieldNames: ['Type_of_licence__c', 'Additional_licence_categories__c'] })
     wiredPicklistOptions({ error, data }) {
         if (data) {
             if (data.Type_of_licence__c) {
                 this.licenseTypes_option = data.Type_of_licence__c.map(value => {
                     return { label: value, value: value };
                 });
             }
             if (data.Additional_licence_categories__c) {
                 this.licenseCategory_option = data.Additional_licence_categories__c.map(value => {
                     return { label: value, value: value };
                 });
             }
         } else if (error) {
             console.error('Error in getting Picklist Values:', error);
         }
     }



    tabs = [
        { id: 1, label: "Onboarding Details", isActive: true }
    ]

    get totalPages() {
        return Math.ceil(this.data.length / this.recordsPerPage);
    }

    get paginatedData() {
        const startIndex = (this.currentPage - 1) * this.recordsPerPage;
        const endIndex = startIndex + this.recordsPerPage;
        return this.data.slice(startIndex, endIndex); 
    }

    get disableNextButton() {
        return this.currentPage === this.totalPages;
    }

    get disablePreviousButton() {
        return this.currentPage === 1;
    }

    handleNextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage = this.currentPage + 1 ;
        }
    }

    handlePreviousPage() {
        if (this.currentPage > 1) {
            this.currentPage = this.currentPage - 1;
        }
    }

    handleOnchangeInput(event){
        const inputPage = Number(event.target.value);
        

        // Check if the "Enter" key was pressed
        if (event.key === 'Enter') {
            if (inputPage >= 1 && inputPage <= this.totalPages) {
                this.currentPage = inputPage; // Navigate to the entered page
            } else {
                // Optionally, reset the input or show an error if the page number is invalid
                event.target.value = this.currentPage;
            }
        }
    }


    FetchMCandSCDetails(){
        this.isLoading = true;
        getMCandSCDetails({ contactId: this.contactId, scStatusList: this.scStatusList })
        .then(result => {

            if (result == null) {
                this.noRecordFound = true;
                this.isLoading = false;
                return;
            }

            this.originalData = JSON.parse(JSON.stringify(result));
            this.data = [...this.originalData];



            for (let x in this.data) {

                this.data[x].hasAccessCode = this.data[x].hasOwnProperty('Access_Code__c') && this.data[x].Access_Code__c !== null ? true : false;
                this.data[x].hasSettledStatus = this.data[x].hasOwnProperty('Settled_Status__c') && this.data[x].Settled_Status__c !== null ? true : false;
                this.data[x].hasBiometric = this.data[x].hasOwnProperty('Biometric_Evidence__c') && this.data[x].Biometric_Evidence__c !== null ? true : false;
                this.data[x].hasEntryDate = this.data[x].hasOwnProperty('Date_of_Entry__c') && this.data[x].Date_of_Entry__c !== null ? true : false;
                this.data[x].hasRTWDoc = this.data[x].hasOwnProperty('Right_to_work_document__c') && this.data[x].Right_to_work_document__c !== null ? true : false;
                this.data[x].hasExpiryDate = this.data[x].hasOwnProperty('RTW_Expiry_Date__c') && this.data[x].RTW_Expiry_Date__c !== null ? true : false;

                this.data[x].hasProfilePic = this.data[x].hasOwnProperty('ProfilePic_Base64') && this.data[x].ProfilePic_Base64 !== null ? true : false;
                this.data[x].visibleRecordMenu = false;
                this.data[x].expressionPass = false;
                this.data[x].expressionFail = false;
                this.data[x].expressionPassTox = false;
                this.data[x].expressionFailTox = false;

                
                if(this.data[x].Is_Existing_Driver__c == true && this.data[x].SC_Status__c == 'Onboarding Initiated'){
                    this.data[x].engageButtonDisable = false;
                }else if(this.data[x].Is_Existing_Driver__c == false && this.data[x].SC_Status__c == 'Documents Completed'){
                    this.data[x].engageButtonDisable = false;
                }else{
                    this.data[x].engageButtonDisable = true;
                }
                

                if (this.data[x].isBackground_Check__c == true) {
                    this.isBackgroundCheckColumn = true
                    this.data[x].BackCheckNotAvailable = false;
                }
                if (this.data[x].isToxicology_Validate__c == true) {
                    this.isToxicologyColumn = true
                    this.data[x].ToxicNotAvailable = false;
                }

                if (this.data[x].isBackground_Check__c == true && this.data[x].Background_Check_Status__c == 'Passed') {
                    this.data[x].BackCheckStatus = true;
                    this.data[x].expressionPass = true;
                }
                if (this.data[x].isBackground_Check__c == true && this.data[x].Background_Check_Status__c == 'Fail') {
                    this.data[x].BackCheckStatus = true;
                    this.data[x].expressionFail = true;
                }

                if (this.data[x].isToxicology_Validate__c == true && this.data[x].Toxicology_Status__c == 'Passed') {
                    this.data[x].ToxicologyCheckStatus = true;
                    this.data[x].expressionPassTox = true;
                }
                if (this.data[x].isToxicology_Validate__c == true && this.data[x].Toxicology_Status__c == 'Fail') {
                    this.data[x].ToxicologyCheckStatus = true;
                    this.data[x].expressionFailTox = true;
                }

                //Onbording Task Progress

                // -- Toxicology -- // 
                if (this.data[x].hasOwnProperty('isToxicology_Validate__c') && this.data[x].isToxicology_Validate__c) {
                    if (this.data[x].hasOwnProperty('Toxicology_Status__c')) {
                        if (this.data[x].Toxicology_Status__c == 'Passed') {
                            this.data[x].ToxicologyProgressIcon = this.toxicGreen;
                        }
                        if (this.data[x].Toxicology_Status__c == 'Fail') {
                            this.data[x].ToxicologyProgressIcon = this.toxicRed;
                        }
                    } else {
                        this.data[x].ToxicologyProgressIcon = this.toxicYellow;
                    }
                } else {
                    this.data[x].ToxicologyProgressIcon = this.toxicDarkGrey;
                }

                // -- Background Check -- // 
                if (this.data[x].hasOwnProperty('isBackground_Check__c') && this.data[x].isBackground_Check__c) {
                    if (this.data[x].hasOwnProperty('Background_Check_Status__c')) {
                        if (this.data[x].Background_Check_Status__c == 'Passed') {
                            this.data[x].BackCheckProgressIcon = this.backCheckGreen;
                        }
                        if (this.data[x].Background_Check_Status__c == 'Fail') {
                            this.data[x].BackCheckProgressIcon = this.backCheckRed;
                        }
                    } else {
                        this.data[x].BackCheckProgressIcon = this.backCheckYellow;
                    }
                } else {
                    this.data[x].BackCheckProgressIcon = this.backCheckDarkGrey;
                }

                // -- Driving Licence -- // 
                if (this.data[x].SC_Status__c == 'Onboarding' || (!this.data[x].hasOwnProperty('Driving_Licence_Number__c') || this.data[x].Driving_Licence_Number__c == null)) {
                    this.data[x].LiceceProgressIcon = this.licenceLightGrey;
                } else {
                    if (this.data[x].isDriving_License_Verify__c) {
                        this.data[x].LiceceProgressIcon = this.licenceGreen;
                    } else {
                        this.data[x].LiceceProgressIcon = this.licencekYellow;
                    }
                    if (this.data[x].hasOwnProperty('Driving_Licence_Expiry_Date__c') && this.data[x].Driving_Licence_Expiry_Date__c) {
                        if (this.checkDLandRTWExpiry(this.data[x].Driving_Licence_Expiry_Date__c) == 'expiring') {
                            this.data[x].LiceceProgressIcon = this.licenceLightRed;
                        }
                        if (this.checkDLandRTWExpiry(this.data[x].Driving_Licence_Expiry_Date__c) == 'expired') {
                            this.data[x].LiceceProgressIcon = this.licenceRed;
                        }

                    }
                }

                //-- Driving License -- Button --//
                this.data[x].isDLExpiring = false;
                this.data[x].isDLExpired = false;
                this.data[x].drivingLicenseVerify = false;
                this.data[x].drivingLicenseNotVerify = false;
                this.data[x].licenseDataNotAvaliable = false;
                this.data[x].allowDLEdit = false;
                this.data[x].requiredDLEdit = true;
                if(this.data[x].hasOwnProperty('Driving_Licence_Number__c') && this.data[x].Driving_Licence_Number__c !== null)
                {
                    if (this.data[x].Driving_Licence_Expiry_Date__c) {
                        let licenseExpiryStatus = this.checkDLandRTWExpiry(this.data[x].Driving_Licence_Expiry_Date__c);
                        this.data[x].licenseExpiredIn = this.calculateLicenseExpiry(this.data[x].Driving_Licence_Expiry_Date__c);
                        if(licenseExpiryStatus == 'expiring'){
                            this.data[x].isDLExpiring = true;
                            this.data[x].allowDLEdit = true;
                        }
                        if(licenseExpiryStatus == 'expired'){
                            this.data[x].isDLExpired = true;
                            this.data[x].allowDLEdit = true;
                            this.data[x].requiredDLEdit = true;
                        }
                    }
                    if(this.data[x].isDLExpiring == false && this.data[x].isDLExpired == false){
                        if(this.data[x].isDriving_License_Verify__c){
                            this.data[x].drivingLicenseVerify = true;
                        }
                        else{
                            this.data[x].drivingLicenseNotVerify = true;
                            this.data[x].allowDLEdit = true;
                        }
                    }
                }else{
                    this.data[x].licenseDataNotAvaliable = true;
                }




                // -- Right To Work -- // 
                if (this.data[x].SC_Status__c == 'Onboarding' || (!this.data[x].hasOwnProperty('Citizenship_Immigration_status__c') || this.data[x].Citizenship_Immigration_status__c == null)) {
                    this.data[x].RtwProgressIcon = this.rtwLightGrey;
                } else {
                    if (this.data[x].is_Right_to_Work_Verify__c) {
                        this.data[x].RtwProgressIcon = this.rtwGreen;
                    } else {
                        this.data[x].RtwProgressIcon = this.rtwYellow;
                    }
                    if (this.data[x].hasOwnProperty('RTW_Expiry_Date__c') && this.data[x].RTW_Expiry_Date__c) {
                        if (this.checkDLandRTWExpiry(this.data[x].RTW_Expiry_Date__c) == 'expiring') {
                            this.data[x].RtwProgressIcon = this.rtwLightRed;
                        }
                        if (this.checkDLandRTWExpiry(this.data[x].RTW_Expiry_Date__c) == 'expired') {
                            this.data[x].RtwProgressIcon = this.rtwRed;
                        }

                    }
                }
                
                //-- Right TO Work -- Button --//
                this.data[x].isRTWExpiring = false;
                this.data[x].isRTWExpired = false;
                this.data[x].rtwLicenseVerify = false;
                this.data[x].rtwLicenseNotVerify = false;
                this.data[x].rtwDataNotAvaliable = false;
                this.data[x].allowRTWEdit = false;
                this.data[x].requiredRTWEdit = true;
                if(this.data[x].hasOwnProperty('Citizenship_Immigration_status__c') && this.data[x].Citizenship_Immigration_status__c !== null)
                {
                    
                    if (this.data[x].RTW_Expiry_Date__c) {
                        let rtwExpiryStatus = this.checkDLandRTWExpiry(this.data[x].RTW_Expiry_Date__c);
                        if(rtwExpiryStatus == 'expiring'){
                            this.data[x].isRTWExpiring = true;
                            this.data[x].allowRTWEdit = true;
                        }
                        if(rtwExpiryStatus == 'expired'){
                            this.data[x].isRTWExpired = true;
                            this.data[x].allowRTWEdit = true;
                            this.data[x].requiredRTWEdit = true;
                        }
                    }
                    if(this.data[x].isRTWExpiring == false && this.data[x].isRTWExpired == false){
                        if(this.data[x].is_Right_to_Work_Verify__c){
                            this.data[x].rtwLicenseVerify = true;
                        }
                        else{
                            this.data[x].rtwLicenseNotVerify = true;
                            this.data[x].allowRTWEdit = true;
                        }
                    }
                }else{
                    this.data[x].rtwDataNotAvaliable = true;
                }



                // -- Contract Signed -- //
                if (this.data[x].SC_Status__c == 'Onboarding' || this.data[x].SC_Status__c == 'Onboarding Initiated' || this.data[x].SC_Status__c == 'Contracts Pending') {
                    this.data[x].SignedProgressIcon = this.signedLightGrey;
                } else if ( this.data[x].SC_Status__c == 'Contracts Sent') {
                    this.data[x].SignedProgressIcon = this.signedYellow;
                } else if(this.data[x].SC_Status__c == 'Documents Completed' || this.data[x].SC_Status__c == 'Engaged'){
                    this.data[x].SignedProgressIcon = this.signedGreen;
                }

                // -- Onboarding Coplete -- //
                if (this.data[x].SC_Status__c == 'Onboarding' || this.data[x].SC_Status__c == 'Onboarding Initiated' || this.data[x].SC_Status__c == 'Contracts Pending') {
                    this.data[x].CompleteProgressIcon = this.completeLightGrey;
                } else if ( this.data[x].SC_Status__c == 'Contracts Sent') {
                    this.data[x].CompleteProgressIcon = this.completeYellow;
                } else if(this.data[x].SC_Status__c == 'Documents Completed' || this.data[x].SC_Status__c == 'Engaged'){
                    this.data[x].CompleteProgressIcon = this.completeGreen;
                }

                if(!(this.data[x].hasOwnProperty('Role__c'))){
                    this.data[x].Role__c = '';
                }

                if(!(this.data[x].hasOwnProperty('End_User_Name__c'))){
                    this.data[x].End_User_Name__c = '';
                }

                if(!(this.data[x].hasOwnProperty('Depot_Name__c'))){
                    this.data[x].Depot_Name__c = '';
                }

            }

            console.log('this.data--> onboarding',  JSON.parse(JSON.stringify(this.data)));
            
            if(this.globalSearchValue != null){
                this.data = this.data.filter(contractor => {
                    const nameMatch = !this.globalSearchValue.toLowerCase() || contractor.Client_Name__c.toLowerCase().includes(this.globalSearchValue.toLowerCase());
                    return nameMatch;
                });
            }
            
            this.isLoading = false;

        })
        .catch(error => {
            console.log('Error While Fetching the Records-->', error);
        });
    }

    handleTabClick(event) {
        this.selectedTabLabel = event.target.dataset.tab;
        this.tabs.forEach(tab => {
            this.isActive = tab.label === this.selectedTabLabel;
        });

        const tabItems = this.template.querySelectorAll('.tab');
        tabItems.forEach(item => item.classList.remove('selectedTab'));
        event.currentTarget.classList.add('selectedTab');

        if (this.selectedTabLabel === 'Onboarding Details') {
            this.isOnboardingActive = true;

        }

    }

    adjustIndicator(tabElement) {
        const indicator = this.template.querySelector('.tab-indicator');
        indicator.style.width = tabElement.offsetWidth + 'px';
        indicator.style.transform = `translateX(${tabElement.offsetLeft}px)`;
    }

    openIncidentModal(event) {

        const contractorId = event.target.dataset.id;
        this.selectedContractor = this.data.find(contractor => contractor.id === contractorId);
        this.isIncidentModalOpen = true;

    }

    handleModalClose() {
        this.isIncidentModalOpen = false;
    }

    verifyClickHandle(event) {
				const startIndex = (this.currentPage - 1) * this.recordsPerPage;
        let currentIndex =  parseInt(startIndex) + parseInt(event.target.dataset.index );

        this.selectedContractor = JSON.parse(JSON.stringify(this.data[currentIndex]));

        if (event.target.name == 'engage') {
            this.selectedContractor['SC_Status__c'] = 'Engaged';
            this.data[currentIndex].SC_Status__c = 'Engaged'; 
            if (this.data[currentIndex].SC_Status__c == 'Engaged') {
                this.data[currentIndex].Engage_Status__c = true;
            }
            
             let changedFields = {
                Id: this.data[currentIndex].Id,
                SC_Status__c: 'Engaged',
                Engage_Status__c: true
            };

            this.callUpdateAccountClient(changedFields);
            this.data = this.data.filter(contractor => {
                return (!contractor.SC_Status__c.toLowerCase().includes('engaged'));
            });

        }

    }

    handleAscDscClick(event) {
        const fieldName = event.currentTarget.dataset.field;
        let sortedData = [...this.data];

        // Toggle between ascending and descending
        const isAscending = this.isAscending;
        this.isAscending = !this.isAscending; // Toggle the state for future sorting

        sortedData.sort((a, b) => {
            let fieldA = a[fieldName];
            let fieldB = b[fieldName];

            if (typeof fieldA === 'string') {
                fieldA = fieldA ? fieldA.toUpperCase() : ''; // Handle case-insensitive sorting for strings
                fieldB = fieldB ? fieldB.toUpperCase() : '';
            }

            if (fieldA < fieldB) {
                return isAscending ? -1 : 1;
            } else if (fieldA > fieldB) {
                return isAscending ? 1 : -1;
            } else {
                return 0;
            }
        });

        this.data = sortedData;
    }


    verifyCPassFailHandle(event) {
				const startIndex = (this.currentPage - 1) * this.recordsPerPage;
        this.currentIndex = parseInt(startIndex) + parseInt(event.target.dataset.index );
        this.backGroundCheckVar = null;
        this.toxicologyCheckVar = null;

        let fileTypeName = null;
        console.log('event.target.name',event.target.name);
        
        if (event.target.name === 'RTW') {
            this.isRightToWorkModalOpen = true;
            this.uploadSectionName = 'Right To Work Check';
            this.sectionTitle = 'Right To Work';
            fileTypeName = 'RTW';
        }

        if (event.target.name === 'RTWnoData') {
            this.rtwNoDataSectionModal = true;
        }

        if (event.target.name === 'Driving') {
            this.isDrivingLicenseModelOpen = true;
            fileTypeName = 'DL';
        }

        if (event.target.name === 'DrivingNoData') {
            this.dlNoDataSectionModal = true;
        }


        if (event.target.name == 'passBgCheck') {
            this.uploadSectionName = 'Background Check';
            this.sectionTitle = 'Background Check';
            this.visibleUploadSection = true;
            this.backGroundCheckVar = 'Passed';
        }

        if (event.target.name == 'failBgCheck') {
            this.uploadSectionName = 'Background Check';
            this.sectionTitle = 'Background Check';
            this.isConfirmModalOpen = true;
            this.backGroundCheckVar = 'Fail';
            this.confirmAction = 'failBackgroundCheck';
        }

        if (event.target.name == 'passToxicology') {
            this.uploadSectionName = 'Toxicology Check';
            this.sectionTitle = 'Toxicology';
            this.visibleUploadSection = true;
            this.toxicologyCheckVar = 'Passed';
        }

        if (event.target.name == 'failToxicology') {
            this.uploadSectionName = 'Toxicology Check';
            this.sectionTitle = 'Toxicology';
            this.isConfirmModalOpen = true;
            this.toxicologyCheckVar = 'Fail';
            this.confirmAction = 'failToxicology';
        }

        this.selectedContractor = JSON.parse(JSON.stringify(this.data[this.currentIndex]));
        this.selectedContractor['currentClickIndex'] = this.currentIndex;

        console.log('this.selectedContractor@@'+JSON.stringify(this.data[this.currentIndex]));
        
        // this.selectedContractorId = this.selectedContractor.Account_ID__c ? this.selectedContractor.Account_ID__c :this.selectedContractor.Id;
         this.selectedContractorId = this.selectedContractor.Id;

        this.selectedContractorName = this.selectedContractor.Client_Name__c;

        if(this.selectedContractor['isRTWExpired'] == true){
            this.hideValidateContent = true;
            this.showExpiredError = true;
        }
        if(this.selectedContractor['isDLExpired'] == true){
            this.hideDLValidateContent = true;
            this.showDLExpiredError = true;
        }
        
        if(this.selectedContractor.hasOwnProperty('Additional_licence_categories__c')){
            this.selectedContractor['Additional_licence_categories__c'] = this.selectedContractor['Additional_licence_categories__c'].split(';');
        }
        
        this.imageLoading = true;
        console.log('this.selectedContractorId onboarding',this.selectedContractorId);
        
        if (fileTypeName != null && this.selectedContractorId != null) {
            getRTWandDLfiles({ accountId: this.selectedContractorId, fileType: fileTypeName })
                .then(result => {
                    if (result != null) {
                        this.imageLoading = false;
                        this.imagesAvailable = true;
                        this.imagesNotAvailable = false;
                        
                        
                        this.selectedContractor['FrontDoc'] = result.Front;
                        this.selectedContractor['BackDoc'] = result.Back;
                    }
                    else{
                        this.imageLoading = false;
                        this.imagesAvailable = false;
                        this.imagesNotAvailable = true;
                    }
                    
                })
                .catch(error => {
                    console.error('Error calling Apex method', error);
                    this.resultMessage = 'Error occurred: ' + error.body.message;
                });
                
        }else {
            this.imageLoading = false;
            this.imagesAvailable = false;
            this.imagesNotAvailable = true;
        }

    }

    uploadHandler(event) {

        let changedFields = {
            Id: this.data[this.currentIndex].Id
        };

        if (this.uploadSectionName == 'Right To Work Check' &&  this.isRTWVerfiedCheck == true &&
            this.data[this.currentIndex].hasAccessCode == true && this.verifiedRTWName != null) {
            this.data[this.currentIndex].is_Right_to_Work_Verify__c = true;
            this.data[this.currentIndex].RTW_Verified_by__c = this.verifiedRTWName;
            this.data[this.currentIndex].rtwLicenseVerify = true;
            this.data[this.currentIndex].rtwLicenseNotVerify = false;

            changedFields.is_Right_to_Work_Verify__c = true;
            changedFields.RTW_Verified_by__c = this.verifiedRTWName;
            changedFields.rtwLicenseVerify = true;
            changedFields.rtwLicenseNotVerify = false;
        }

        if (this.uploadSectionName == 'Background Check' && this.backGroundCheckVar == 'Passed') {
            this.data[this.currentIndex].BackCheckStatus = true;
            this.data[this.currentIndex].expressionPass = true;
            this.data[this.currentIndex].expressionFail = false;
            this.data[this.currentIndex].backGroundCheckVar = this.backGroundCheckVar;
            this.data[this.currentIndex].BackCheckProgressIcon = this.backCheckGreen;

            changedFields.BackCheckStatus = true;
            changedFields.expressionPass = true;
            changedFields.expressionFail = false;
            changedFields.backGroundCheckVar = this.backGroundCheckVar;
            changedFields.BackCheckProgressIcon = this.backCheckGreen;

        }

        if (this.uploadSectionName == 'Toxicology Check' && this.toxicologyCheckVar == 'Passed') {
            this.data[this.currentIndex].ToxicologyCheckStatus = true;
            this.data[this.currentIndex].expressionPassTox = true;
            this.data[this.currentIndex].expressionFailTox = false;
            this.data[this.currentIndex].toxicologyCheckVar = this.toxicologyCheckVar;
            this.data[this.currentIndex].ToxicologyProgressIcon = this.toxicGreen;

            changedFields.ToxicologyCheckStatus = true;
            changedFields.expressionPassTox = true;
            changedFields.expressionFailTox = false;
            changedFields.toxicologyCheckVar = this.toxicologyCheckVar;
            changedFields.ToxicologyProgressIcon = this.toxicGreen;
        }



        this.callUpdateAccountClient(changedFields);
        this.backGroundCheckVar = null;
        this.toxicologyCheckVar = null;


    }

    handleConfirm() {

        const currentDate = new Date().toISOString();

        let changedFields = {
            Id: this.data[this.selectedContractor.currentClickIndex].Id,
            Disengaged_Date__c: currentDate
        };

        if (this.confirmAction == 'failBackgroundCheck') {
            this.data[this.selectedContractor.currentClickIndex].backGroundCheckVar = 'Fail';
            this.data[this.selectedContractor.currentClickIndex].SC_Status__c = 'Failed Onboarding';
            this.data[this.selectedContractor.currentClickIndex].BackCheckStatus = true;
            this.data[this.selectedContractor.currentClickIndex].expressionPass = false;
            this.data[this.selectedContractor.currentClickIndex].expressionFail = true;

            changedFields.backGroundCheckVar = 'Fail';
            changedFields.SC_Status__c = 'Failed Onboarding';
            changedFields.BackCheckStatus = true;
            changedFields.expressionPass = false;
            changedFields.expressionFail = true;
            

        }
        if (this.confirmAction == 'failToxicology') {
            this.data[this.selectedContractor.currentClickIndex].toxicologyCheckVar = 'Fail';
            this.data[this.selectedContractor.currentClickIndex].SC_Status__c = 'Failed Onboarding';
            this.data[this.selectedContractor.currentClickIndex].ToxicologyCheckStatus = true;
            this.data[this.selectedContractor.currentClickIndex].expressionPassTox = false;
            this.data[this.selectedContractor.currentClickIndex].expressionFailTox = true;

            changedFields.toxicologyCheckVar = 'Fail';
            changedFields.SC_Status__c = 'Failed Onboarding';
            changedFields.ToxicologyCheckStatus = true;
            changedFields.expressionPassTox = false;
            changedFields.expressionFailTox = true;
        }



        this.data[this.selectedContractor.currentClickIndex].Disengaged_Date__c = currentDate;

        this.callUpdateAccountClient(changedFields);
        this.closeModal();
        this.data = this.data.filter(contractor => {
            return (!contractor.SC_Status__c.toLowerCase().includes('failed onboarding'));
        });

    }

    callUpdateAccountClient(updatedJsonData) {
        updateAccountClient({ selectedContractorToUpdate: updatedJsonData })
            .then(() => {
                this.closeModal();
                this.FetchMCandSCDetails();
                this.dispatchEvent(new ShowToastEvent({ title: 'Success', message: 'Record Updated Successfully!', variant: 'success' }));
            })
            .catch(error => {
                console.error('Error updating contractor details: ', error);
            });
    }



    onchangeSCDetails(event) {
        const value = event.target.value.toLowerCase();

        // Update the relevant property based on the name of the input field
        if (event.target.name === 'SearchName') {
            this.searchName = value;
        } else if (event.target.name === 'SelectEndUser') {
            this.selectEndUser = value;
            this.selectedValueEndUser = event.target.value;
        } else if (event.target.name === 'selectDepot') {
            this.selectDepot = value;
            this.selectedValueDepot = event.target.value;
        } else if (event.target.name === 'role') {
            this.selectedRole = value;
            this.selectedValueRole = event.target.value;
            
        }

        // Filter the data based on all selected criteria
        this.data = this.originalData.filter(contractor => {
            const nameMatch = !this.searchName || contractor.Driver_Name__c.toLowerCase().includes(this.searchName);
            const endUserMatch = !this.selectEndUser || contractor.End_User_Name__c.toLowerCase().includes(this.selectEndUser);
            const depotMatch = !this.selectDepot || contractor.Depot_Name__c.toLowerCase().includes(this.selectDepot);
            const roleMatch = !this.selectedRole || contractor.Role__c.toLowerCase().includes(this.selectedRole);

            return nameMatch && endUserMatch && depotMatch && roleMatch;
        });
    }

    connectedCallback() {
        this.isLoading = true;
        this.selectedTabLabel = 'Onboarding Details';

        const style = document.createElement('style');
        style.innerText = `
                
                .dialogueHeader {
                    border-bottom-style: none !important;
                    border-top-left-radius: 15px !important;
                    border-top-right-radius: 15px !important;
                }

                .dialogueFooter {
                    border-top-style: none !important;
                    border-bottom-left-radius: 15px !important;
                    border-bottom-right-radius: 15px !important;
                }

                .citizenship-status .slds-grid.slds-wrap{
                    margin-top:1px !important;
                }

                .right-to-work-modal .slds-modal__container{
                    max-width: 45rem !important; 
                    box-shadow: unset !important;
                } 
                .file-upload-modal .slds-modal__container{
                    max-width: 28rem !important; 
                    box-shadow: unset !important;
                } 
                .confirmModal .slds-modal__container{
                    box-shadow: unset !important;
                }
                .expiryDate-edit label{
                    display: none !important;
                }
                .licenseExpiryDate-edit label{
                    display: none !important;
                }
                .fileBtn button{
                    border: 1px solid var(--color-Active-button-bg) !important;
                    background-color: var(--color-Active-button-bg) !important;
                    color:var(--color-Active-button-font) !important;
                }
        `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 10);



        getUserContact({ userId: USER_ID })
            .then(result => {
                this.contactId = result;

                this.FetchMCandSCDetails();

                

                setTimeout(() => {

                    getEndUserMCDepotDetails({ contactId: this.contactId })
                        .then((result) => {
                            this.parsedResultForDepot = JSON.parse(result);


                            const uniqueDepotNames = new Set();
                            var uniqueEndUser = {};
                            this.parsedResultForDepot.forEach(item => {
                                if (item.End_User_Account__c) {
                                    if (uniqueEndUser[item.End_User_Account__c] == undefined) {
                                        uniqueDepotNames.add(item);
                                        uniqueEndUser[item.End_User_Account__c] = item;
                                    }
                                }
                            });
                            // Convert set to array and format options
                            this.depotOptions = [{ label: 'None', value: '' },
                            ...Array.from(uniqueDepotNames).map(item =>
                            ({
                                label: item.End_User_Account__r.Name,
                                value: item.End_User_Account__r.Name
                            }))
                            ];

                            this.relatedDepotOptions = [{ label: 'None', value: '' },
                            ...Array.from(this.parsedResultForDepot).map(item =>
                            ({
                                label: item.Name,
                                value: item.Name
                            }))
                            ];

                        })
                        .catch((error) => {
                            console.log('Error:', error);
                            this.spinner = false;
                        });


                    getMCDepotDetails({ contactId: this.contactId })
                        .then((response) => {
                            if (response != null) {
                                var depotResult = JSON.parse(response);
                                for (var i = 0; i < depotResult.length; i++) {
                                    this.collectdepots = {
                                        'label': depotResult[i].label,
                                        'value': depotResult[i].value
                                    };
                                    this.depotList = [...this.depotList, this.collectdepots];
                                    this.spinner = false;
                                }
                            }

                        })
                        .catch((error) => {
                            console.log('Error:', error);
                            this.spinner = false;
                        });

                }, 3000);

                getRolePicklistValues({ contactId: this.contactId })
                .then(data => {
    
                    this.roleOptions = [{ label: 'None', value: '' }];
                    this.roleOptions = this.roleOptions.concat(data.map(role => {
                        return { label: role, value: role };
                    }));
                })
                .catch(error => {
                    console.error('Error fetching role picklist values:', error);
                });

            });

        document.addEventListener('click', this.handleOutsideClick.bind(this));

    }

    checkDLandRTWExpiry(dlandRTWExpiryDate) {
        let expiryDate = new Date(dlandRTWExpiryDate);
        let currentDate = new Date();
        let timeDiff = expiryDate - currentDate;
        let daysDiff = Math.floor(timeDiff / (1000 * 60 * 60 * 24));


        if (daysDiff < 0) {
            return 'expired';
        } else if (daysDiff >= 0 && daysDiff <= 90) {
            return 'expiring';
        } else {
            return 'valid';
        }
    }



    renderedCallback() {
        const element = this.template.querySelector('[data-tab="' + this.selectedTabLabel + '"]');
        if (element) {
            element.classList.add('selectedTab');
        } else {
            console.log('Element not found');
        }
    }

    handleAddContractor(event) {
        this.visibleNewContractorModal = true;
    }

    handleFinished(event) {
        this.visibleNewContractorModal = false;
    }

    closeModal(event) {
        this.selectedContractor = {};
        this.visibleNewContractorModal = false;
        this.visibleUploadSection = false;
        this.backGroundCheckVar = '';
        this.toxicologyCheckVar = '';
        this.isConfirmModalOpen = false;
        this.confirmAction = null
        this.openDisengageConfirm = false;

        this.isRightToWorkModalOpen = false;
        this.isDrivingLicenseModelOpen = false;

        this.rightToWorkEditOpen = false;
        this.drivingLicenseEditOpen = false;
        this.hideValidateContent = false;
        this.hideDLValidateContent = false;
        this.showExpiredError = false;
        this.showDLExpiredError =false;
        this.isFileModuleError = false;
        this.fileModuleError = '';

        this.rtwNoDataSectionModal = false;
        this.dlNoDataSectionModal = false;

        this.showFileUploadButton = false;

        
        
    }

    handleRecordMenuClick(event) {
        let selectedDriverId = event.target.dataset.selectedId;
        event.stopPropagation();
        // this.visibleRecordMenu = !this.visibleRecordMenu;

        this.data = this.data.map(contractor => {
            if (contractor.Id === selectedDriverId) {
                return { ...contractor, visibleRecordMenu: !contractor.visibleRecordMenu };
            } else {
                return { ...contractor, visibleRecordMenu: false }; // Hide menu for other records
            }
        });
    }

    handleOutsideClick(event) {

        this.data = this.data.map(contractor => {
            const dropdownMenu = this.template.querySelector('.dropdownMenu');

            if (contractor.visibleRecordMenu && (!dropdownMenu || !dropdownMenu.contains(event.target))) {
                return { ...contractor, visibleRecordMenu: false };
            }
            return contractor;
        });
    }

    openDisengageConfirmClick(event) {
        this.selectedDriverId = event.target.dataset.selectedId;
        this.openDisengageConfirm = true;
    }

    handleDisengageClick(event) {
        let selectedDriverData = this.data.find(record => record.Id === this.selectedDriverId);
        selectedDriverData.SC_Status__c = 'Disengaged';

        let changedFields = {
            Id: selectedDriverData.Id,
            SC_Status__c: 'Disengaged'
        };

        this.callUpdateAccountClient(changedFields);
        this.data = this.data.filter(contractor => {
            return (!contractor.SC_Status__c.toLowerCase().includes('disengaged'));
        });
        this.openDisengageConfirm = false;
    }

    calculateLicenseExpiry(expiryDate) {
        if (expiryDate) {
            const expiry = new Date(expiryDate);
            const today = new Date();

            if (expiry < today) {
                return 'Expired';
            }

            let years = expiry.getFullYear() - today.getFullYear();
            let months = expiry.getMonth() - today.getMonth();
            let days = expiry.getDate() - today.getDate();

            // Adjust for negative values if the days or months are negative
            if (days < 0) {
                months -= 1;
                days += new Date(today.getFullYear(), today.getMonth() + 1, 0).getDate(); // Days in the current month
            }

            if (months < 0) {
                years -= 1;
                months += 12;
            }

            // Build the display string based on the calculated values
            let expiryString = '';
            if (years > 0) {
                expiryString += `${years} Year${years > 1 ? 's' : ''} `;
            }
            if (months > 0) {
                expiryString += `${months} Month${months > 1 ? 's' : ''} `;
            }
            if (days > 0) {
                expiryString += `${days} Day${days > 1 ? 's' : ''}`;
            }
            return expiryString.trim() || 'Expired';
        }
    }

    handleDriverProfile(event) {

        let selectedDriverId = event.target.dataset.selectedId;
        let selectedDriverData = this.data.filter(record => record.Id === selectedDriverId);

        // this[NavigationMixin.Navigate]({
        //     type: 'comm__namedPage',
        //     attributes: {
        //         name: 'Driver_Profile__c'
        //     },
        //     state: {
        //         recordId: selectedDriverId
        //     }
        // });
        let baseUrl = window.location.origin;

        let targetUrl = `${baseUrl}/mcsite/s/driver-profile?recordId=${selectedDriverId}`;

        // Open in a new browser tab
        window.open(targetUrl, '_blank');
    }

    handleRTWEditClick(event){
        
        this.rightToWorkEditOpen = !this.rightToWorkEditOpen;
        this.selectedContractorId = event.currentTarget.dataset.selectedId;
        this.selectedOption = 'RTW';
        if(this.selectedContractor.isRTWExpired == false){
            this.hideValidateContent = !this.hideValidateContent;
            if(this.hideValidateContent && this.selectedContractor.hasAccessCode == false){
                this.showFileUploadButton = true;
            }else{
                this.showFileUploadButton = false;
            }
        }
        
        if(this.selectedContractor.isRTWExpired == true){
            //this.hideValidateContent = !this.hideValidateContent;
            
            
            if(this.hideValidateContent){
                if(this.selectedContractor.hasAccessCode == false){
                    this.showFileUploadButton = !this.showFileUploadButton;
                }else{
                    this.showFileUploadButton = false;
                }
            }
        }
        this.showFrontBackRadioBtn = false;
        this.fileErrorMessage = '';
        
    }

    handleDLEditClick(event){
        this.drivingLicenseEditOpen = !this.drivingLicenseEditOpen;
        this.selectedContractorId = event.currentTarget.dataset.selectedId;
        this.selectedOption = 'DL';
        if(this.selectedContractor.isDLExpiring == true ){
            this.hideDLValidateContent = !this.hideDLValidateContent;
            if(this.hideDLValidateContent){
                this.showFileUploadButton = true;
            }else{
                this.showFileUploadButton = false;
            }
        }
        if(this.selectedContractor.isDLExpired == true ){
            if(this.hideDLValidateContent){
                this.showFileUploadButton = !this.showFileUploadButton;
            }
        }
        if(this.selectedContractor.drivingLicenseNotVerify == true ){
            this.hideDLValidateContent = !this.hideDLValidateContent;
            this.showFileUploadButton = this.hideDLValidateContent;
        }
        this.recordBasedLicenseCategory = this.licenseCategory_option.map(option => {
            return {
                ...option,
                checked: this.selectedContractor['Additional_licence_categories__c'].includes(option.value)
            };
        });
        this.fileErrorMessage = '';
        this.showFrontBackRadioBtn = true;
    }

    deactivateFlag() {
        this.isBackgroundCheckModelOpen = false;
        this.isToxicologyModelOpen = false;
        this.selectedContractor = {};
        this.hideValidateContent = false;
        this.hideDLValidateContent = false;
        this.showExpiredError =false;
        this.showDLExpiredError =false;
        this.showFileUploadButton = false;
    }

    clickFrontBackUpload(event) {
        if(this.selectedOption == 'DL'){
            this.showFrontBackRadioBtn = true;
        }else{
            this.showFrontBackRadioBtn = false;
        }
        this.isFileUploadOpned = true;
        this.showImageCaptureModal = true;
        this.showFileUploadModal = true;
        this.showProfileUploadModal = false;
        this.isFileModuleError = false;
        this.fileModuleError = '';
    }

    handleFileCancel(event) {
        this.isFileUploadOpned = false;
    }

    handleSaveFiles(event) {
        const childComp = this.template.querySelector('c-image-capture');
        if (childComp) {
            const data = childComp.getUploadDocs();
            
            if (data) {
                if (data.uploadFrontFiles.length > 0 || data.capturedFrontFiles.length > 0) {
                    this.frontDocFiles = data.uploadFrontFiles.length > 0 ? data.uploadFrontFiles : data.capturedFrontFiles;
                    this.selectedContractor.FrontDoc = this.frontDocFiles[0].preview;
                    this.imagesNotAvailable = false;
                    this.imagesAvailable = true;
                } else {
                    this.fileModuleError = 'Please Upload the related Front File';
                    this.isFileModuleError = true;
                    return;
                }
                if(this.showFrontBackRadioBtn){
                    if (data.uploadBackFiles.length > 0 || data.capturedBackFiles.length > 0) {
                        this.backDocFiles = data.uploadBackFiles.length > 0 ? data.uploadBackFiles : data.capturedBackFiles;
                        this.selectedContractor.BackDoc = this.backDocFiles[0].preview;
                    } else {
                        this.fileModuleError = 'Please Upload the related Back File';
                        this.isFileModuleError = true;
                        return;
                    }
                }
            } else {
                console.log('No data returned from child component');
            }
        }else {
            console.error('Child component not found');
        }
        this.isFileUploadOpned = false;
    }

    rejectHandler(event) {

        if (event.target.name === 'RTWReject') {
            this.closeModal();
            this.isRightToWorkModalOpen = false;
        }

        if (event.target.name === 'drivingReject') {
            this.closeModal();
            this.isDrivingLicenseModelOpen = false;
        }


    }

    handleDLVerifiedCheck(event) {
        this.isDLVerfiedCheck = !this.isDLVerfiedCheck;
    }

    handleDLVerifiedName(event) {
        this.verifiedDLName = event.target.value;
    }

    handleRTWVerifiedCheck(event) {
        this.isRTWVerfiedCheck = !this.isRTWVerfiedCheck;
    }

    handleRTWVerifiedName(event) {
        this.verifiedRTWName = event.target.value;
    }

    validateHandler(event) {

        let updateProceed = false;
        let updateType = event.target.dataset.updateType;
        let targetName = event.target.name;
        const childComponent = this.template.querySelector('c-gconnect-file-upload');
        if (childComponent) {
            let childData = childComponent.getUpdateType();

            let childUpdateType = childData.updateType;
            let childtargetName = childData.targetName;
            if (childUpdateType != null) {
                updateType = childUpdateType;
                targetName = childtargetName;
            }
        } else {
            updateType = event.target.dataset.updateType;
            targetName = event.target.name;
        }

        let changedFields = {};
        
         
        if (targetName === 'RTWValidate' && (this.isRTWVerfiedCheck == false || this.verifiedRTWName == null)){
            this.showValidateError = true;
            return;
        }else{
            this.showValidateError = false;
            if (targetName === 'RTWValidate' && this.isRTWVerfiedCheck == false && this.selectedContractor.hasAccessCode == true && updateType == 'validate') {
                this.visibleUploadSection = false;
                return;
            }
            if (targetName === 'RTWValidate' && this.isRTWVerfiedCheck == true && this.selectedContractor.hasAccessCode == true && updateType == 'validate') {
                this.visibleUploadSection = true;
                this.isRightToWorkModalOpen = false;
                return;
            }
            if (targetName === 'RTWValidate' && this.isRTWVerfiedCheck == true && this.selectedContractor.hasAccessCode == false && updateType == 'validate' && this.verifiedRTWName != null) {
                this.selectedContractor['is_Right_to_Work_Verify__c'] = true;
                this.data[this.selectedContractor.currentClickIndex].is_Right_to_Work_Verify__c = true;
                this.data[this.selectedContractor.currentClickIndex].RTW_Verified_by__c = this.verifiedRTWName;
                this.data[this.selectedContractor.currentClickIndex].rtwLicenseVerify = true;
                this.data[this.selectedContractor.currentClickIndex].rtwLicenseNotVerify = false;
                this.data[this.selectedContractor.currentClickIndex].RtwProgressIcon = this.rtwGreen;
                this.data[this.selectedContractor.currentClickIndex].isRTWExpiring = false;
                updateProceed = true;

                changedFields = {
                    Id: this.data[this.selectedContractor.currentClickIndex].Id,
                    is_Right_to_Work_Verify__c: true,
                    RTW_Verified_by__c: this.verifiedRTWName,
                    rtwLicenseVerify: true,
                    rtwLicenseNotVerify: false,
                    RtwProgressIcon: this.rtwGreen,
                    isRTWExpiring: false
                };
            }
        }
        
        if (targetName === 'drivingValidate' && (this.isDLVerfiedCheck == false || this.verifiedDLName == null)){
            this.showDLValidateError = true;
            return;
        }else{
            this.showDLValidateError = false;

            if (targetName === 'drivingValidate' && this.verifiedDLName != null && this.isDLVerfiedCheck == true) {
                this.selectedContractor['isDriving_License_Verify__c'] = true;
                this.data[this.selectedContractor.currentClickIndex].isDriving_License_Verify__c = true;
                this.data[this.selectedContractor.currentClickIndex].Driving_License_Verified_by__c = this.verifiedDLName;
                this.data[this.selectedContractor.currentClickIndex].drivingLicenseVerify = true;
                this.data[this.selectedContractor.currentClickIndex].drivingLicenseNotVerify = false;
                this.data[this.selectedContractor.currentClickIndex].LiceceProgressIcon = this.licenceGreen;
                this.data[this.selectedContractor.currentClickIndex].isDLExpiring = false;
                updateProceed = true;

                changedFields = {
                    Id: this.data[this.selectedContractor.currentClickIndex].Id,
                    isDriving_License_Verify__c: true,
                    Driving_License_Verified_by__c: this.verifiedDLName,
                    drivingLicenseVerify: true,
                    drivingLicenseNotVerify: false,
                    LiceceProgressIcon: this.licenceGreen,
                    isDLExpiring: false
                };
            }
        }
        
        if(updateProceed == true){
            console.log('OUTPUT : data',JSON.stringify(this.data));
            this.callUpdateAccountClient(changedFields);
        }
        

    }

    onChangeLicenseDetails(event){
        const fieldName = event.target.name;
        const fieldValue = event.target.value.trim();
        const contractorIndex = this.selectedContractor.currentClickIndex;
    
        if (fieldName === 'licenseExpiryDate') {
            const selectedDate = new Date(fieldValue);
            const minDate = new Date();
            minDate.setHours(0, 0, 0, 0);
    
            if (selectedDate < minDate) {
                event.target.setCustomValidity("Past date is not allowed.");
            } else {
                event.target.setCustomValidity("");
                this.data[contractorIndex].licenseExpiryDate = fieldValue;
            }
            event.target.reportValidity();
        } else if (fieldName === 'typeOfLicense') {
            this.applyLicenseNumberValidation = fieldValue !== 'International';
            this.data[contractorIndex].typeOfLicense = fieldValue;
        } else if (event.target.type === 'checkbox') {
            const selectedValues = [];
            this.template.querySelectorAll('.cBox').forEach(checkbox => {
                if (checkbox.checked) {
                    selectedValues.push(checkbox.value);
                }
            });
            this.data[contractorIndex].licenseCategory = selectedValues.join(';');
        } else if (fieldName === 'licenseNumber') {
            const licenseNumberPattern = /^[A-Z0-9]*$/;
            let errorMessage = '';
    
            if (!licenseNumberPattern.test(fieldValue) && this.applyLicenseNumberValidation) {
                errorMessage = 'Licence number must be alphanumeric.';
            } else if ((fieldValue.length < 16 || fieldValue.length > 18) && this.applyLicenseNumberValidation) {
                errorMessage = 'Licence number must be between 16 and 18 characters.';
            }
    
            if (!errorMessage) {
                this.data[contractorIndex].licenseNumber = fieldValue;
            }
            event.target.setCustomValidity(errorMessage);
            event.target.reportValidity();
        } else if (fieldName === 'pointOfLicense') {
            this.data[contractorIndex].pointOfLicense = fieldValue;
        }
    
    }

    onChangeRTWDetails(event){

        const fieldName = event.target.name;
        const fieldValue = event.target.value.trim();
        const contractorIndex = this.selectedContractor.currentClickIndex;

        if (fieldName == 'expiryDate') {
            const selectedDate = new Date(fieldValue);
            const minDate = new Date();
            minDate.setHours(0, 0, 0, 0);
            if (selectedDate < minDate) {
                event.target.setCustomValidity("Past date is not allowed.");
            } else {
                event.target.setCustomValidity("");
                this.data[contractorIndex].expiryDate = fieldValue;
            }
            event.target.reportValidity();
        }
    }

    async saveRTWandDLdata(){
        
        let allFieldsValid = true;
        const childComp = this.template.querySelector('c-image-capture');
        let inputFields;
        if(this.selectedOption == 'RTW'){
            inputFields = this.template.querySelectorAll('.expiryDate-edit');
        }else{
            inputFields = this.template.querySelectorAll('.licenseNumber,.licenseExpiryDate-edit,.typeOfLicense');
        }
        
        inputFields.forEach(inputField => {
            inputField.reportValidity();
            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus();
            }
        });

        if(this.imagesAvailable){
            this.fileErrorMessage = false;
        }else{
            if (this.frontDocFiles.length == 0 || (this.showFrontBackRadioBtn && this.backDocFiles.length == 0)) {
                this.fileErrorMessage = true;
                if(this.data[this.selectedContractor.currentClickIndex].hasAccessCode == false && this.selectedOption == 'RTW'){
                    return;
                }
                else if (this.selectedOption == 'DL'){
                    return;
                }
            } else {
                this.fileErrorMessage = false;
            }
        }
       
        if (allFieldsValid) {
            
        const changedFields = { Id: this.data[this.selectedContractor.currentClickIndex].Id };
            if(this.selectedOption == 'RTW'){
                if (this.data[this.selectedContractor.currentClickIndex].hasAccessCode == false && this.fileErrorMessage == false) {
                
                    await this.uploadAllFiles();
                    if (childComp) {
                        childComp.resetFiles();
                    }
                }

                this.data[this.selectedContractor.currentClickIndex].is_Right_to_Work_Verify__c = false;
                this.data[this.selectedContractor.currentClickIndex].RTW_Verified_by__c = null;
                this.data[this.selectedContractor.currentClickIndex].rtwLicenseVerify = false;

                changedFields.is_Right_to_Work_Verify__c = false;
                changedFields.RTW_Verified_by__c = null;
                changedFields.rtwLicenseVerify = false;
                
                changedFields.expiryDate = this.data[this.selectedContractor.currentClickIndex].expiryDate;

                if (this.checkDLandRTWExpiry(this.data[this.selectedContractor.currentClickIndex].RTW_Expiry_Date__c) == 'expiring') {
                    this.data[this.selectedContractor.currentClickIndex].isRTWExpired = false;
                    this.data[this.selectedContractor.currentClickIndex].isRTWExpiring = true;
                    this.data[this.selectedContractor.currentClickIndex].rtwLicenseNotVerify = false;

                    changedFields.isRTWExpired = false;
                    changedFields.isRTWExpiring = true;
                    changedFields.rtwLicenseNotVerify = false;
                }else{
                    this.data[this.selectedContractor.currentClickIndex].isRTWExpired = false;
                    this.data[this.selectedContractor.currentClickIndex].isRTWExpiring = false;
                    this.data[this.selectedContractor.currentClickIndex].rtwLicenseNotVerify = true;

                    changedFields.isRTWExpired = false;
                    changedFields.isRTWExpiring = false;
                    changedFields.rtwLicenseNotVerify = true;
                }
                
            }
            if(this.selectedOption == 'DL'){
               
                if (this.fileErrorMessage == false) {
                    await this.uploadAllFiles();
                    if (childComp) {
                        childComp.resetFiles();
                    }
                }

                this.data[this.selectedContractor.currentClickIndex].isDriving_License_Verify__c = false;
                this.data[this.selectedContractor.currentClickIndex].Driving_License_Verified_by__c = null;
                this.data[this.selectedContractor.currentClickIndex].drivingLicenseVerify = false;

                changedFields.isDriving_License_Verify__c = false;
                changedFields.Driving_License_Verified_by__c = null;
                changedFields.drivingLicenseVerify = false;

                changedFields.licenseExpiryDate = this.data[this.selectedContractor.currentClickIndex].licenseExpiryDate;
                changedFields.typeOfLicense = this.data[this.selectedContractor.currentClickIndex].typeOfLicense;
                changedFields.licenseCategory = this.data[this.selectedContractor.currentClickIndex].licenseCategory;
                changedFields.licenseNumber = this.data[this.selectedContractor.currentClickIndex].licenseNumber;
                changedFields.pointOfLicense = this.data[this.selectedContractor.currentClickIndex].pointOfLicense;

                if (this.checkDLandRTWExpiry(this.data[this.selectedContractor.currentClickIndex].Driving_Licence_Expiry_Date__c) == 'expiring') {
                    this.data[this.selectedContractor.currentClickIndex].isDLExpired = false;
                    this.data[this.selectedContractor.currentClickIndex].isDLExpiring = true;
                    this.data[this.selectedContractor.currentClickIndex].drivingLicenseNotVerify = false;

                    changedFields.isDLExpired = false;
                    changedFields.isDLExpiring = true;
                    changedFields.drivingLicenseNotVerify = false;

                }else{
                    this.data[this.selectedContractor.currentClickIndex].isDLExpired = false;
                    this.data[this.selectedContractor.currentClickIndex].isDLExpiring = false;
                    this.data[this.selectedContractor.currentClickIndex].drivingLicenseNotVerify = true;

                    changedFields.isDLExpired = false;
                    changedFields.isDLExpiring = false;
                    changedFields.drivingLicenseNotVerify = true;

                }
                
            }
            await this.callUpdateAccountClient(changedFields);
        }
    }

    uploadAllFiles() {
        this.uploadFiles = [...this.frontDocFiles, ...this.backDocFiles];
        this.backDocFiles = [];
        this.frontDocFiles = [];
        
        this.handleUpload();
    }

    handleUpload() {
        
        try {
            for (const file of this.uploadFiles) {

                let fileDocName = this.selectedContractor.Client_Name__c + '_' + this.selectedOption + ' ' + file.docType;
                let docType = null;
                if (this.selectedOption == 'DL') {
                    if (file.docType == 'Front') {
                        docType = 'Driving License Front';
                    } else {
                        docType = 'Driving License Back';
                    }
                }
                else {
                    if (file.docType == 'Front') {
                        docType = 'Right To Work Front';
                    } else {
                        docType = 'Right To Work Back';
                    }
                }
                console.log('this.selectedContractorId@@ onbording upload rtw',this.selectedContractorId);
                
                saveUplodededFiles({ parentId: this.selectedContractorId, fileName: fileDocName, base64Data: file.base64Data, contentType: file.fileType, docType: docType });
                
                this.dispatchEvent(new ShowToastEvent({ title: 'Success', message: 'Files Uploaded Successfully', variant: 'success' }));

            }
        }catch (error) {
            console.error('Error in handleUpload:',error);
        }
    }

    

    rtwDataAdded(event){
        const addRTWExpiryDate = event.detail.rtwExpiryDate;
         if( addRTWExpiryDate != null || addRTWExpiryDate != undefined  || addRTWExpiryDate != ''){
            if (this.checkDLandRTWExpiry(addRTWExpiryDate) == 'expiring' ) {
                this.data[this.currentIndex].rtwDataNotAvaliable = false;
                this.data[this.currentIndex].isRTWExpiring = true;
                this.data[this.currentIndex].rtwLicenseNotVerify = false;
            }else{
                this.data[this.currentIndex].rtwDataNotAvaliable = false;
                this.data[this.currentIndex].isRTWExpiring = false;
                this.data[this.currentIndex].rtwLicenseNotVerify = true;
                this.data[this.currentIndex].RtwProgressIcon = this.rtwYellow;
            }
        }else{
            this.data[this.currentIndex].rtwDataNotAvaliable = false;
            this.data[this.currentIndex].isRTWExpiring = false;
            this.data[this.currentIndex].rtwLicenseNotVerify = true;
            this.data[this.currentIndex].RtwProgressIcon = this.rtwYellow;
        }
        this.FetchMCandSCDetails();
        this.rtwNoDataSectionModal = false;
        this.dispatchEvent(new ShowToastEvent({ title: 'Success', message: 'Data Added Successfully', variant: 'success' }));
    }

    dlDataAdded(event){
        const addDLExpiryDate = event.detail.dlExpiryDate;
         if( addDLExpiryDate != null || addDLExpiryDate != undefined  || addDLExpiryDate != '') {
            if (this.checkDLandRTWExpiry(addDLExpiryDate) == 'expiring') {
                this.data[this.currentIndex].licenseDataNotAvaliable = false;
                this.data[this.currentIndex].isDLExpiring = true;
                this.data[this.currentIndex].drivingLicenseNotVerify = false;
            }else{
                this.data[this.currentIndex].licenseDataNotAvaliable = false;
                this.data[this.currentIndex].isDLExpiring = false;
                this.data[this.currentIndex].drivingLicenseNotVerify = true;
                this.data[this.currentIndex].LiceceProgressIcon = this.licencekYellow;
                
            }
        }else{
            this.data[this.currentIndex].licenseDataNotAvaliable = false;
            this.data[this.currentIndex].isDLExpiring = false;
            this.data[this.currentIndex].drivingLicenseNotVerify = true;
            this.data[this.currentIndex].LiceceProgressIcon = this.licencekYellow;
        }
        this.FetchMCandSCDetails();
        this.dlNoDataSectionModal = false;
        this.dispatchEvent(new ShowToastEvent({ title: 'Success', message: 'Data Added Successfully', variant: 'success' }));
    }

    disconnectedCallback() {
        document.removeEventListener('click', this.handleOutsideClick.bind(this));
    }

}