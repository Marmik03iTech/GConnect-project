import { LightningElement, track, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

import getUserContact from '@salesforce/apex/AccountMainContractorController.getUserContact';
import getMCandSCDetails from '@salesforce/apex/AccountMainContractorController.getMCandSCDetails';
import updateAccountClient from '@salesforce/apex/AccountMainContractorController.updateAccountClient';

import getMCDepotDetails from '@salesforce/apex/AccountMainContractorController.getMCDepotDetails';
import getEndUserMCDepotDetails from '@salesforce/apex/AccountMainContractorController.getEndUserMCDepotDetails';
import getRolePicklistValues from '@salesforce/apex/AccountMainContractorController.getRolePicklistValues';
import getRTWandDLfiles from '@salesforce/apex/AccountMainContractorController.getRTWandDLfiles';

import fetchDeductionRemainAmt from '@salesforce/apex/DeductionController.fetchDeductionRemainAmt';

import saveUplodededFiles from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import USER_ID from "@salesforce/user/Id";
import { CurrentPageReference } from 'lightning/navigation';

import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';

export default class GconnectContractor extends NavigationMixin(LightningElement) {

    @api recordId;
    @track data = [];
    @track originalData = [];

    @track fileUploadIcon = `${HEADER_ICONS}/HeaderIcons/FileUpload.png`;
    @track ascDscIcon = `${HEADER_ICONS}/HeaderIcons/AscDsc.png`;
    @track recordMenuIcon = `${HEADER_ICONS}/HeaderIcons/RecordMenu.png`;
    @track editIcon = `${HEADER_ICONS}/HeaderIcons/Edit.png`;

    @track collectDetails = {};
    @track depotList = [];
    @track depotOptions = [];
    @track relatedDepotOptions = [];
    @track selectedDepotName;
    @track roleOptions = [];
    @track error;
    @track contactId;
    selectedTabLabel;
    isGeneralActive = true;
    isComplianceActive = false;
    isFinanceActive = false;
    @track visibleNewContractorModal = false;

    @track isRightToWorkModalOpen = false;
    @track isDrivingLicenseModelOpen = false;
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

    @track parsedResultForDepot = [];
    SelectEndUser;
    selectDepot;
    selectedRole;

    @track uploadSectionName;
    @track sectionTitle;
    @track visibleUploadSection = false;
    @track isConfirmModalOpen = false;

    @track backGroundCheckVar = false;
    @track toxicologyCheckVar = false;
    @track scStatusVar = null;

    @track currentIndex;


    @track imageLoading = true;
    @track imagesNotAvailable = false;
    @track imagesAvailable = false;
    isAscending = true;
    @track confirmAction = null;
    @track filteredStatusList = ['Engaged', 'Dormant'];

    @track isDLVerfiedCheck = false;
    @track verifiedDLName = null;

    @track isRTWVerfiedCheck = false;
    @track verifiedRTWName = null;

    @track visibleRecordMenu = false;
    @track isBackgroundCheckColumn = false;
    @track isToxicologyColumn = false;

    @track selectedDriverId;
    @track openDisengageConfirm = false;
    @track drivingLicenseExpiryDate;

    @track isDisenegaeLoader = false;
    @track hasActiveDeduction = false;
    @track remainDeductionList = [];
    @track totalRemainDeductionBalance = 0;

    @track SearchName;
    @track selectedValueEndUser;
    @track selectedValueDepot;
    @track selectedValueRole;

   
    @track rightToWorkEditOpen = false;
    @track drivingLicenseEditOpen = false;

    @track hideValidateContent = false;
    @track showExpiredError = false

    @track hideDLValidateContent = false;
    @track showDLExpiredError = false; 

    @track showFileUploadButton = false;

    @track isFileUploadOpned = false;
    @track showImageCaptureModal = false;
    @track showFileUploadModal = false;
    @track showProfileUploadModal = false;
    @track isFileModuleError = false;
    @track fileModuleError = '';
    @track frontDocFiles = [];
    @track backDocFiles = [];
    @track fileErrorMessage = false;
    @track uploadFiles = [];
    @track rtwNoDataSectionModal = false;
    @track dlNoDataSectionModal = false;

    @track selectedContractorName;

    @track showDLValidateError = false;
    @track showValidateError = false;

    @track currentPageGeneral = 1;
    @track currentPageCompliance = 1;
    @track currentPageFinance = 1;
    @track recordsPerPage = 25;

    @track licenseTypes_option = [];
    @track licenseCategory_option = [];
    @track applyLicenseNumberValidation = false;
    @track recordBasedLicenseCategory = [];

    @track showFrontBackRadioBtn = true;
    @track noRecordFound = false;


    tabs = [
        { id: 1, label: "General Details", isActive: true },
        { id: 2, label: "Compliance", isActive: false },
        { id: 3, label: "Finance", isActive: false }
    ]

    get totalPagesGeneral() {
        return Math.ceil(this.data.length / this.recordsPerPage);
    }

    get paginatedDataGeneral() {
        const startIndex = (this.currentPageGeneral - 1) * this.recordsPerPage;
        const endIndex = startIndex + this.recordsPerPage;
        return this.data.slice(startIndex, endIndex); 
    }

    get disableNextGeneralButton() {
        return this.currentPageGeneral === this.totalPagesGeneral;
    }

    get disablePreviousGeneralButton() {
        return this.currentPageGeneral === 1;
    }


    connectedCallback() {
        this.isLoading = true;
        this.selectedTabLabel = 'General Details';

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
                    background-color: var(--color-secondary) !important;
                    border:none;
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
                                    
                                }
                            }

                        })
                        .catch((error) => {
                            console.log('Error:', error);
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

    renderedCallback() {
        const element = this.template.querySelector('[data-tab="' + this.selectedTabLabel + '"]');
        if (element) {
            element.classList.add('selectedTab');
        } else {
            console.log('Element not found');
        }
    }

    handleNextGeneralPage() {
        if (this.currentPageGeneral < this.totalPagesGeneral) {
            this.currentPageGeneral = this.currentPageGeneral + 1 ;
        }
    }

    handlePreviousGeneralPage() {
        if (this.currentPageGeneral > 1) {
            this.currentPageGeneral = this.currentPageGeneral - 1;
        }
    }

    handleOnchangeInputGeneralPage(event){
        const inputPage = Number(event.target.value);
        

        // Check if the "Enter" key was pressed
        if (event.key === 'Enter') {
            if (inputPage >= 1 && inputPage <= this.totalPagesGeneral) {
                this.currentPageGeneral = inputPage; // Navigate to the entered page
            } else {
                // Optionally, reset the input or show an error if the page number is invalid
                event.target.value = this.currentPageGeneral;
            }
        }
    }

    //------------------------------------------------------------------------------

    get totalPagesCompliance() {
        return Math.ceil(this.data.length / this.recordsPerPage);
    }

    get paginatedDataCompliance() {
        const startIndex = (this.currentPageCompliance - 1) * this.recordsPerPage;
        const endIndex = startIndex + this.recordsPerPage;
        return this.data.slice(startIndex, endIndex); 
    }

    get disableNextComplianceButton() {
        return this.currentPageCompliance === this.totalPagesCompliance;
    }

    get disablePreviousComplianceButton() {
        return this.currentPageCompliance === 1;
    }

    handleNextCompliancePage() {
        if (this.currentPageCompliance < this.totalPagesCompliance) {
            this.currentPageCompliance = this.currentPageCompliance + 1 ;
        }
    }

    handlePreviousCompliancePage() {
        if (this.currentPageCompliance > 1) {
            this.currentPageCompliance = this.currentPageCompliance - 1;
        }
    }

    handleOnchangeInputCompliancePage(event){
        const inputPage = Number(event.target.value);
        

        // Check if the "Enter" key was pressed
        if (event.key === 'Enter') {
            if (inputPage >= 1 && inputPage <= this.totalPagesCompliance) {
                this.currentPageCompliance = inputPage; // Navigate to the entered page
            } else {
                // Optionally, reset the input or show an error if the page number is invalid
                event.target.value = this.currentPageCompliance;
            }
        }
    }

    //-------------------------------------------------------------------------------

    get totalPagesFinance() {
        return Math.ceil(this.data.length / this.recordsPerPage);
    }

    get paginatedDataFinance() {
        const startIndex = (this.currentPageFinance - 1) * this.recordsPerPage;
        const endIndex = startIndex + this.recordsPerPage;
        return this.data.slice(startIndex, endIndex); 
    }

    get disableNextFinanceButton() {
        return this.currentPageFinance === this.totalPagesFinance;
    }

    get disablePreviousFinanceButton() {
        return this.currentPageFinance === 1;
    }

    handleNextFinancePage() {
        if (this.currentPageFinance < this.totalPagesFinance) {
            this.currentPageFinance = this.currentPageFinance + 1 ;
        }
    }

    handlePreviousFinancePage() {
        if (this.currentPageFinance > 1) {
            this.currentPageFinance = this.currentPageFinance - 1;
        }
    }

    handleOnchangeInputFinancePage(event){
        const inputPage = Number(event.target.value);
        

        // Check if the "Enter" key was pressed
        if (event.key === 'Enter') {
            if (inputPage >= 1 && inputPage <= this.totalPagesFinance) {
                this.currentPageFinance = inputPage; // Navigate to the entered page
            } else {
                // Optionally, reset the input or show an error if the page number is invalid
                event.target.value = this.currentPageFinance;
            }
        }
    }

    //-------------------------------------------------------------------------------

    @wire(CurrentPageReference)
    getPageParameters(currentPageReference) {
        if (currentPageReference) {
            
            this.globalSearchValue = currentPageReference.state.name;
            if(this.globalSearchValue != null && this.data != null){
                if(this.originalData != null){
                    this.data = [...this.originalData];
                }
                
                this.data = this.data.filter(contractor => {
                    const nameMatch = !this.globalSearchValue.toLowerCase() || contractor.Client_Name__c.toLowerCase().includes(this.globalSearchValue.toLowerCase());
                    return nameMatch;
                });
            }
            if(currentPageReference.state.complianceFilter != null){
                this.complianceFilter = currentPageReference.state.complianceFilter;
                this.complianceFilterSearch();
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

     FetchMCandSCDetails(){
        let accountIdList = [];
        this.isLoading = true;
        getMCandSCDetails({ contactId: this.contactId, scStatusList: this.filteredStatusList })
        .then(result => {

            if (result == null) {
                this.noRecordFound = true;
                this.isLoading = false;
                return;
            }
            
            this.originalData = JSON.parse(JSON.stringify(result));
            this.data = [...this.originalData];
            
            
            
            this.data.forEach((item) => {

                accountIdList.push(item.id);
                item.visibleRecordMenu = false;
                item.hasAccessCode = item.hasOwnProperty('Access_Code__c') && item.Access_Code__c !== null ? true : false;
                item.hasSettledStatus = item.hasOwnProperty('Settled_Status__c') && item.Settled_Status__c !== null ? true : false;
                item.hasBiometric = item.hasOwnProperty('Biometric_Evidence__c') && item.Biometric_Evidence__c !== null ? true : false;
                item.hasEntryDate = item.hasOwnProperty('Date_of_Entry__c') && item.Date_of_Entry__c !== null ? true : false;
                item.hasRTWDoc = item.hasOwnProperty('Right_to_work_document__c') && item.Right_to_work_document__c !== null ? true : false;
                item.hasExpiryDate = item.hasOwnProperty('RTW_Expiry_Date__c') && item.RTW_Expiry_Date__c !== null ? true : false;
                item.hasProfilePic = item.hasOwnProperty('ProfilePic_Base64') && item.ProfilePic_Base64 !== null ? true : false;
                item.VAT_Number_Entry__c = item.hasOwnProperty('VAT_Number_Entry__c') && item.VAT_Number_Entry__c !== null ? item.VAT_Number_Entry__c : '-';
                item.URT_Number_Entry__c = item.hasOwnProperty('URT_Number_Entry__c') && item.URT_Number_Entry__c !== null ? item.URT_Number_Entry__c : '-';
                

                item.totalscore  = Math.ceil(item.Score__c);
                item.scoreStyle = this.getProgressStyle(Math.ceil(item.Score__c));

                item.isDLExpiring = false;
                item.isDLExpired = false;
                item.drivingLicenseVerify = false;
                item.drivingLicenseNotVerify = false;
                item.licenseDataNotAvaliable = false;
                item.allowDLEdit = false;
                item.requiredDLEdit = true;
                if(item.hasOwnProperty('Driving_Licence_Number__c') && item.Driving_Licence_Number__c !== null)
                {
                    if (item.Driving_Licence_Expiry_Date__c) {
                        let licenseExpiryStatus = this.checkDLandRTWExpiry(item.Driving_Licence_Expiry_Date__c);
                        item.licenseExpiredIn = this.calculateLicenseExpiry(item.Driving_Licence_Expiry_Date__c);
                        if(licenseExpiryStatus == 'expiring'){
                            item.isDLExpiring = true;
                            item.allowDLEdit = true;
                        }
                        if(licenseExpiryStatus == 'expired'){
                            item.isDLExpired = true;
                            item.allowDLEdit = true;
                            item.requiredDLEdit = true;
                        }
                    }
                    if(item.isDLExpiring == false && item.isDLExpired == false){
                        if(item.isDriving_License_Verify__c){
                            item.drivingLicenseVerify = true;
                        }
                        else{
                            item.drivingLicenseNotVerify = true;
                            item.allowDLEdit = true;
                        }
                    }
                }else{
                    item.licenseDataNotAvaliable = true;
                }


                item.isRTWExpiring = false;
                item.isRTWExpired = false;
                item.rtwLicenseVerify = false;
                item.rtwLicenseNotVerify = false;
                item.rtwDataNotAvaliable = false;
                item.allowRTWEdit = false;
                item.requiredRTWEdit = true;
                if(item.hasOwnProperty('Citizenship_Immigration_status__c') && item.Citizenship_Immigration_status__c !== null)
                {
                    if (item.RTW_Expiry_Date__c) {
                        let rtwExpiryStatus = this.checkDLandRTWExpiry(item.RTW_Expiry_Date__c);
                        if(rtwExpiryStatus == 'expiring'){
                            item.isRTWExpiring = true;
                            item.allowRTWEdit = true;
                        }
                        if(rtwExpiryStatus == 'expired'){
                            item.isRTWExpired = true;
                            item.allowRTWEdit = true;
                            item.requiredRTWEdit = true;
                        }
                    }
                    if(item.isRTWExpiring == false && item.isRTWExpired == false){
                        if(item.is_Right_to_Work_Verify__c){
                            item.rtwLicenseVerify = true;
                        }
                        else{
                            item.rtwLicenseNotVerify = true;
                            item.allowRTWEdit = true;
                        }
                    }
                }else{
                    item.rtwDataNotAvaliable = true;
                }

                switch (item.SC_Status__c) {
                    case 'Engaged':
                        item.statusClass = 'status-green';
                        item.contractClass = 'rtwVerifiedButton';
                        item.contractLabel = 'Signed';
                        item.displaysign = true;
                        item.isEngagedDormant = true;
                        break;
                    case 'Dormant':
                        item.statusClass = 'status-yellow';
                        item.contractClass = 'rtwVerifiedButton';
                        item.contractLabel = 'Signed';
                        item.displaysign = true;
                        item.isEngagedDormant = true;
                        break;
                    case 'Documents Completed':
                        item.statusClass = 'labelTypeButton';
                        item.contractClass = 'rtwVerifiedButton';
                        item.contractLabel = 'Signed';
                        item.displaysign = true;
                        item.isEngagedDormant = false;
                        break;
                    case 'Disengaged':
                        item.statusClass = 'labelTypeButton';
                        item.contractClass = 'rtwVerifiedButton';
                        item.contractLabel = 'Signed';
                        item.displaysign = true;
                        item.isEngagedDormant = false;
                        break;
                    case 'Contracts Sent':
                        item.statusClass = 'labelTypeButton';
                        item.contractClass = 'rtwButton';
                        item.contractLabel = 'Pending'
                        item.displaysign = false;
                        item.isEngagedDormant = false;
                        break;
                    case 'Contracts Pending':
                        item.statusClass = 'labelTypeButton';
                        item.contractClass = 'rtwButton';
                        item.contractLabel = 'Pending'
                        item.displaysign = false;
                        item.isEngagedDormant = false;
                        break;
                    case 'Onboarding Initiated':
                        item.statusClass = 'labelTypeButton';
                        item.contractClass = 'rtwButton';
                        item.contractLabel = 'Pending'
                        item.displaysign = false;
                        item.isEngagedDormant = false;
                        break;
                    case 'Onboarding':
                        item.statusClass = 'labelTypeButton';
                        item.contractClass = 'rtwButton';
                        item.contractLabel = 'Pending'
                        item.displaysign = false;
                        item.isEngagedDormant = false;
                        break;
                    default:
                        item.statusClass = 'labelTypeButton';
                        item.contractClass = 'labelTypeButton';
                        item.contractLabel = item.SC_Status__c;
                        item.displaysign = false;
                        item.isEngagedDormant = false;
                        break;
                }
                if (item.isBackground_Check__c == true) {
                    this.isBackgroundCheckColumn = true
                }
                if (item.isToxicology_Validate__c == true) {
                    this.isToxicologyColumn = true
                }

                if (item.Background_Check_Status__c == 'Passed') {
                    item.BackCheckStatus = true;
                    item.expressionBackPass = true;
                } else if (item.Background_Check_Status__c == 'Fail') {
                    item.BackCheckStatus = true;
                    item.expressionBackPass = false;
                } else {
                    item.BackCheckStatus = false;
                    item.expressionBackPass = false;
                }
                if (item.Toxicology_Status__c == 'Passed') {
                    item.ToxicologyCheckStatus = true;
                    item.expressionPassTox = true;
                } else if (item.Toxicology_Status__c == 'Fail') {
                    item.ToxicologyCheckStatus = true;
                    item.expressionPassTox = false;
                }
                else {
                    item.ToxicologyCheckStatus = false;
                    item.expressionPassTox = false;
                }


                if (item.isDriving_License_Verify__c && item.is_Right_to_Work_Verify__c && item.SC_Status__c == 'Engaged'
                    && this.isBackgroundCheckColumn && (item.Background_Check_Status__c == 'Passed' || item.backGroundCheckVar == 'Passed')
                    && this.isToxicologyColumn && (item.Toxicology_Status__c == 'Passed' || item.toxicologyCheckVar == 'Passed')) {
                    item.isEvidence_Checked__c = true;
                }
                else if (item.isDriving_License_Verify__c && item.is_Right_to_Work_Verify__c && item.SC_Status__c == 'Engaged'
                    && this.isBackgroundCheckColumn == false
                    && this.isToxicologyColumn && (item.Toxicology_Status__c == 'Passed' || item.toxicologyCheckVar == 'Passed')) {
                    item.isEvidence_Checked__c = true;
                }
                else if (item.isDriving_License_Verify__c && item.is_Right_to_Work_Verify__c && item.SC_Status__c == 'Engaged'
                    && this.isBackgroundCheckColumn && (item.Background_Check_Status__c == 'Passed' || item.backGroundCheckVar == 'Passed')
                    && this.isToxicologyColumn == false) {
                    item.isEvidence_Checked__c = true;
                }
                else if (item.isDriving_License_Verify__c && item.is_Right_to_Work_Verify__c && item.SC_Status__c == 'Engaged'
                    && this.isBackgroundCheckColumn == false && this.isToxicologyColumn == false) {
                    item.isEvidence_Checked__c = true;
                }
                else {
                    item.isEvidence_Checked__c = false;
                }

                if (item) {
                
                    if (!item.hasOwnProperty('Role__c')) {
                        item.Role__c = '';
                    }

                    if (!item.hasOwnProperty('End_User_Name__c')) {
                        item.End_User_Name__c = '';
                    }

                    if (!item.hasOwnProperty('Depot_Name__c')) {
                        item.Depot_Name__c = '';
                    }
                }


            })
            console.log('this.data--> Engaged',  JSON.parse(JSON.stringify(this.data)));
            if(this.globalSearchValue != null){
                this.data = this.data.filter(contractor => {
                    const nameMatch = !this.globalSearchValue.toLowerCase() || contractor.Client_Name__c.toLowerCase().includes(this.globalSearchValue.toLowerCase());
                    return nameMatch;
                });
            }
            if(this.complianceFilter != null){
                this.complianceFilterSearch();
            }
            this.isLoading = false;

        }).catch(error => {
            console.log('Error while Fetching the records', error);
        });
     }

    complianceFilterSearch(){
        if(this.data ==null || this.data.length == 0) return;

        this.data = this.data.filter(contractor => {
            let isMatch = true;
            if(this.complianceFilter == 'validDL' ){
                isMatch = !contractor.isDriving_License_Verify__c && contractor.SC_Status__c== 'Engaged';
            }
            else if(this.complianceFilter == 'validRTW' ){
                isMatch = !contractor.is_Right_to_Work_Verify__c && contractor.SC_Status__c== 'Engaged';
            }
            else if(this.complianceFilter == 'validBGC' ){
                isMatch = (!contractor.isBackground_Check__c || contractor.Background_Check_Status__c != 'Passed') && contractor.SC_Status__c== 'Engaged';
            }
            else if(this.complianceFilter == 'validToxicology' ){
                isMatch = (!contractor.isToxicology_Validate__c || contractor.Toxicology_Status__c != 'Passed') && contractor.SC_Status__c== 'Engaged';
            }
            else if(this.complianceFilter == 'expiredDL' ){
                isMatch =  contractor.DL_Expiration__c == 'Expired' && contractor.SC_Status__c== 'Engaged';
            }
            else if(this.complianceFilter == 'expiredRTW' ){
                isMatch = contractor.RTW_Expiration__c == 'Expired' && contractor.SC_Status__c== 'Engaged';
            }
            
            return isMatch;
        });

        const tabItems = this.template.querySelectorAll('.tab');
        tabItems.forEach(item => item.classList.remove('selectedTab'));
        tabItems.forEach(item => {
            if (item.dataset.tab === 'Compliance') {
                item.classList.add('selectedTab');
            }
        });
        this.selectedTabLabel = 'Compliance';

        this.isGeneralActive = false;
        this.isComplianceActive = true;
        this.isFinanceActive = false;
        
    }

    handleTabClick(event) {
        this.selectedTabLabel = event.target.dataset.tab;
        this.tabs.forEach(tab => {
            this.isActive = tab.label === this.selectedTabLabel;
        });

        const tabItems = this.template.querySelectorAll('.tab');
        tabItems.forEach(item => item.classList.remove('selectedTab'));
        event.currentTarget.classList.add('selectedTab');

        if (this.selectedTabLabel === 'General Details') {
            this.isGeneralActive = true;
            this.isComplianceActive = false;
            this.isFinanceActive = false;
        }
        else if (this.selectedTabLabel === 'Compliance') {
            this.isGeneralActive = false;
            this.isComplianceActive = true;
            this.isFinanceActive = false;
        }
        else if (this.selectedTabLabel === 'Finance') {
            this.isGeneralActive = false;
            this.isComplianceActive = false;
            this.isFinanceActive = true;
        }
        //this.adjustIndicator(event.currentTarget);   

    }

    adjustIndicator(tabElement) {
        const indicator = this.template.querySelector('.tab-indicator');
        indicator.style.width = tabElement.offsetWidth + 'px';
        indicator.style.transform = `translateX(${tabElement.offsetLeft}px)`;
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

    verifyClickHandle(event) {

        this.deactivateFlag();
		const startIndex = (this.currentPageCompliance - 1) * this.recordsPerPage;
        this.currentIndex = parseInt(startIndex) + parseInt(event.target.dataset.index );
				
		let fileTypeName = null;
        this.backGroundCheckVar = null;
        this.toxicologyCheckVar = null;


        if (event.target.name === 'RTW') {
            this.isRightToWorkModalOpen = true;
            this.uploadSectionName = 'Right To Work Check';
            this.sectionTitle = 'Right To Work';
            //this.visibleUploadSection = true;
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
            this.isBackgroundCheckModelOpen = true;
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
            this.isToxicologyModelOpen = true;
        }

        if (event.target.name == 'failToxicology') {
            this.uploadSectionName = 'Toxicology Check';
            this.sectionTitle = 'Toxicology';
            this.isConfirmModalOpen = true;
            this.backGroundCheckVar = 'Fail';
            this.confirmAction = 'failToxicology';
        }


        if (event.target.name === 'contracts') {
            this.isContractsModelOpen = true;
        }

        if (event.target.name === 'evidence complete') {
            this.isEvidenceCompleteModelOpen = true;
        }
        this.selectedContractor = JSON.parse(JSON.stringify(this.data[this.currentIndex]));
        this.selectedContractor['currentClickIndex'] = this.currentIndex;
        // this.selectedContractorId = this.data[this.currentIndex].Account_ID__c ? this.data[this.currentIndex].Account_ID__c: this.data[this.currentIndex].Id;
        this.selectedContractorId = this.data[this.currentIndex].Id;
        console.log('this.data[this.currentIndex]@@@',this.data[this.currentIndex]);
        console.log('this.selectedContractorId',this.selectedContractorId);
        this.selectedContractorName = this.selectedContractor.Client_Name__c;

        if(this.selectedContractor['isRTWExpired'] == true){
            this.hideValidateContent = true;
            this.showExpiredError = true;
        }else{
            this.hideValidateContent = false;
            this.showExpiredError = false;
        }

        if(this.selectedContractor['isDLExpired'] == true){
            this.hideDLValidateContent = true;
            this.showDLExpiredError = true;
        }else{
            this.hideDLValidateContent = false;
            this.showDLExpiredError = false;
        }


        if(this.selectedContractor.hasOwnProperty('Additional_licence_categories__c')){
            this.selectedContractor['Additional_licence_categories__c'] = this.selectedContractor['Additional_licence_categories__c'].split(';');
        }
        
        this.imageLoading = true;
        
        if (fileTypeName != null && this.selectedContractorId != null) {
            getRTWandDLfiles({ accountId: this.selectedContractorId, fileType: fileTypeName })
                .then(result => {
                    console.log('get rtw dl data engagged',JSON.stringify(result));
                    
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
    

    closeModal() {
        this.isRightToWorkModalOpen = false;
        this.isDrivingLicenseModelOpen = false;
        this.isBackgroundCheckModelOpen = false;
        this.isToxicologyModelOpen = false;
        this.isContractsModelOpen = false;
        this.isEvidenceCompleteModelOpen = false;
        this.selectedContractor = {};
        this.visibleNewContractorModal = false;
        this.visibleUploadSection = false;

        this.isDLVerfiedCheck = false;
        this.isRTWVerfiedCheck = false;
        this.verifiedDLName = null;
        this.verifiedRTWName = null;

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
    }

    deactivateFlag() {
        this.isBackgroundCheckModelOpen = false;
        this.isToxicologyModelOpen = false;
        this.selectedContractor = {};
        this.hideValidateContent = false;
        this.hideDLValidateContent = false;
        this.showExpiredError = false;
        this.showDLExpiredError =false;
        this.showFileUploadButton = false;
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

        if (targetName === 'RTWValidate' && (this.isRTWVerfiedCheck == false || this.verifiedRTWName == null)){
            this.showValidateError = true;
            return;
        }else{
            this.showValidateError = false;
            if (targetName === 'RTWValidate'  && this.isRTWVerfiedCheck == false && this.selectedContractor.hasAccessCode == true && updateType == 'validate') {
                this.visibleUploadSection = false;
                return;
            }
            if (targetName === 'RTWValidate'  && this.isRTWVerfiedCheck == true && this.selectedContractor.hasAccessCode == true && updateType == 'validate') {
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
                updateProceed = true;
            }
            if (targetName === 'RTWValidate' && this.isRTWVerfiedCheck == true && this.selectedContractor.hasAccessCode == true && updateType == 'upload' && this.verifiedRTWName != null) {
                this.selectedContractor['is_Right_to_Work_Verify__c'] = true;
                this.data[this.selectedContractor.currentClickIndex].is_Right_to_Work_Verify__c = true;
                this.data[this.selectedContractor.currentClickIndex].RTW_Verified_by__c = this.verifiedRTWName;
                this.data[this.selectedContractor.currentClickIndex].rtwLicenseVerify = true;
                this.data[this.selectedContractor.currentClickIndex].rtwLicenseNotVerify = false;
                updateProceed = true;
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
                updateProceed = true;
            }
        }


        if (this.uploadSectionName == 'Background Check' && this.backGroundCheckVar == 'Passed') {
            this.data[this.selectedContractor.currentClickIndex].BackCheckStatus = true;
            this.data[this.selectedContractor.currentClickIndex].expressionBackPass = true;
            this.data[this.selectedContractor.currentClickIndex].backGroundCheckVar = 'Passed';
            updateProceed = true;
        }

        if (this.uploadSectionName == 'Toxicology Check' && this.toxicologyCheckVar == 'Passed') {

            this.data[this.selectedContractor.currentClickIndex].ToxicologyCheckStatus = true;
            this.data[this.selectedContractor.currentClickIndex].expressionPassTox = true;
            this.data[this.selectedContractor.currentClickIndex].toxicologyCheckVar = 'Passed';
            updateProceed = true;
        }
        if(updateProceed == true){
            this.callUpdateAccountClient(this.data[this.selectedContractor.currentClickIndex]);
        }

    }



    handleConfirm() {
        if (this.confirmAction === 'failBackgroundCheck') {
            this.data[this.selectedContractor.currentClickIndex].backGroundCheckVar = 'Fail';
            this.data[this.selectedContractor.currentClickIndex].SC_Status__c = 'Disengaged';
            this.data[this.selectedContractor.currentClickIndex].BackCheckStatus = true;
            this.data[this.selectedContractor.currentClickIndex].expressionBackPass = false;
        }
        if (this.confirmAction === 'failToxicology') {
            this.data[this.selectedContractor.currentClickIndex].toxicologyCheckVar = 'Fail';
            this.data[this.selectedContractor.currentClickIndex].SC_Status__c = 'Disengaged';
            this.data[this.selectedContractor.currentClickIndex].ToxicologyCheckStatus = true;
            this.data[this.selectedContractor.currentClickIndex].expressionPassTox = false;
        }


        this.closeConfirmModal();
        this.callUpdateAccountClient(this.data[this.selectedContractor.currentClickIndex]);


        this.data = this.data.filter(contractor => {
            return (!contractor.SC_Status__c.toLowerCase().includes('disengaged'));
        });
    }



    callUpdateAccountClient(updatedJsonData) {
        if (updatedJsonData.isDriving_License_Verify__c && updatedJsonData.is_Right_to_Work_Verify__c && updatedJsonData.SC_Status__c == 'Engaged'
            && this.isBackgroundCheckColumn && (updatedJsonData.Background_Check_Status__c == 'Passed' || updatedJsonData.backGroundCheckVar == 'Passed')
            && this.isToxicologyColumn && (updatedJsonData.Toxicology_Status__c == 'Passed' || updatedJsonData.toxicologyCheckVar == 'Passed')) {
            updatedJsonData.isEvidence_Checked__c = true;
        }
        else if (updatedJsonData.isDriving_License_Verify__c && updatedJsonData.is_Right_to_Work_Verify__c && updatedJsonData.SC_Status__c == 'Engaged'
            && this.isBackgroundCheckColumn == false
            && this.isToxicologyColumn && (updatedJsonData.Toxicology_Status__c == 'Passed' || updatedJsonData.toxicologyCheckVar == 'Passed')) {
            updatedJsonData.isEvidence_Checked__c = true;
        }
        else if (updatedJsonData.isDriving_License_Verify__c && updatedJsonData.is_Right_to_Work_Verify__c && updatedJsonData.SC_Status__c == 'Engaged'
            && this.isBackgroundCheckColumn && (updatedJsonData.Background_Check_Status__c == 'Passed' || updatedJsonData.backGroundCheckVar == 'Passed')
            && this.isToxicologyColumn == false) {
            updatedJsonData.isEvidence_Checked__c = true;
        }
        else if (updatedJsonData.isDriving_License_Verify__c && updatedJsonData.is_Right_to_Work_Verify__c && updatedJsonData.SC_Status__c == 'Engaged'
            && this.isBackgroundCheckColumn == false && this.isToxicologyColumn == false) {
            updatedJsonData.isEvidence_Checked__c = true;
        }
        else {
            updatedJsonData.isEvidence_Checked__c = false;
        }
        
        console.log('updatedJsonData-->', updatedJsonData);
        //console.log('this.FetchMCandSCDetails()-->', this.FetchMCandSCDetails());
        
        updateAccountClient({ selectedContractorToUpdate: updatedJsonData })
            .then(() => {
                this.FetchMCandSCDetails();
                this.closeModal();
                this.dispatchEvent(new ShowToastEvent({ title: 'Success', message: 'Record Updated Successfully!', variant: 'success' }));
            })
            .catch(error => {
                console.error('Error updating contractor details: ', error);
            });
    }

    closeConfirmModal() {
        this.isConfirmModalOpen = false;
        this.confirmAction = null;
        this.openDisengageConfirm = false;
    }

    handleCancel() {
        this.closeConfirmModal();
    }

    calculateTotalScore(data) {
        data.forEach(record => {
            let totalSections = 3;
            let verifiedSections = 0;

            // Check various verification statuses and increment accordingly
            if (record.is_Right_to_Work_Verify__c) {
                verifiedSections++;
            }
            if (record.isBackground_Check__c) {
                totalSections++;
                if (record.Background_Check_Status__c === 'Passed') {
                    verifiedSections++;
                }
            }
            if (record.isToxicology_Validate__c) {
                totalSections++;
                if (record.Toxicology_Status__c === 'Passed') {
                    verifiedSections++;
                }
            }

            if (record.SC_Status__c === 'Documents Completed' || record.SC_Status__c === 'Engaged') {
                verifiedSections++;
            }
            if (record.isDriving_License_Verify__c) {
                verifiedSections++;
            }

            // Calculate initial totalscore
            let totalscore = Math.floor((verifiedSections / totalSections) * 100);

            // Apply deduction based on driving license expiry status
            if (record.Driving_Licence_Expiry_Date__c) {
                let dlStatus = this.checkDLandRTWExpiry(record.Driving_Licence_Expiry_Date__c);
                if (dlStatus === 'expired') {
                    totalscore -= 10; // Deduct 10 for expired status
                } else if (dlStatus === 'expiring') {
                    totalscore -= 5; // Deduct 5 for expiring status
                }
            }

            if (record.RTW_Expiry_Date__c) {
                let RTWStatus = this.checkDLandRTWExpiry(record.RTW_Expiry_Date__c);
                if (RTWStatus === 'expired') {
                    totalscore -= 10; // Deduct 10 for expired status
                } else if (RTWStatus === 'expiring') {
                    totalscore -= 5; // Deduct 5 for expiring status
                }
            }

            // Ensure the total score is non-negative
            record.totalscore = Math.max(totalscore, 0);

            // Update the style based on the calculated score
            record.scoreStyle = this.getProgressStyle(record.totalscore);
        });

        return data;
    }


    getProgressStyle(score) {
        let color = 'var(--color-secondary)'; // Default to green for 80-100
        if (score < 40) {
            color = 'var(--color-chart-danger)'; // Red for 0-39
        } else if (score < 80) {
            color = 'var(--color-button-verify-pending-bg)'; // Yellow for 40-79
        }
        return `background: conic-gradient(${color} 0% ${score}%,  #fff ${score}% 100%);`;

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

        if (event.target.name === 'backgroundCheckReject') {
            this.closeModal();
            this.isBackgroundCheckModelOpen = false;
        }

        if (event.target.name === 'toxicologyReject') {
            this.closeModal();
            this.isToxicologyModelOpen = false;
        }

        if (event.target.name === 'contractReject') {
            this.closeModal();
            this.isContractsModelOpen = false;
        }

        if (event.target.name === 'evidenceReject') {
            this.closeModal();
            this.isEvidenceCompleteModelOpen = false;
        }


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
            const nameMatch = !this.searchName || contractor.Client_Name__c.toLowerCase().includes(this.searchName);
            const endUserMatch = !this.selectEndUser || contractor.End_User_Name__c.toLowerCase().includes(this.selectEndUser);
            const depotMatch = !this.selectDepot || contractor.Depot_Name__c.toLowerCase().includes(this.selectDepot);
            const roleMatch = !this.selectedRole || contractor.Role__c.toLowerCase().includes(this.selectedRole);

            return nameMatch && endUserMatch && depotMatch && roleMatch;
        });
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

    

    handleAddContractor(event) {
        this.visibleNewContractorModal = true;
    }

    handleFinished(event) {
        this.visibleNewContractorModal = false;
    }

    handleUploadFile(event) {
        this.template.querySelector("lightning-file-upload").click()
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
    


    handleRecordMenuClick(event) {
        let selectedDriverId = event.target.dataset.selectedId;
        event.stopPropagation();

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
        this.isDisenegaeLoader = true;
        console.log('this.data[0].Main_Contractor__c : ',this.data[0].Main_Contractor__c);
        this.selectedDriverId = event.target.dataset.selectedId;
        fetchDeductionRemainAmt({ 
            applicationId: this.selectedDriverId, 
            mainContractorId: this.data[0].Main_Contractor__c 
        })
        .then(result => {
            console.log('Deduction Response:', JSON.stringify(result));

            this.hasActiveDeduction = result.hasActiveDeduction;
            this.deductionList = result.deductions || [];
            this.totalRemainDeductionBalance = this.deductionList.reduce((sum, d) => sum + d.balanceAmount, 0);
            this.isDisenegaeLoader = false;
        })
        .catch(error => {
            console.error('Error fetching deductions:', error);
            this.hasActiveDeduction = false;
            this.deductionList = [];
            this.totalRemainDeductionBalance = 0;
            this.isDisenegaeLoader = false;
        });
        this.openDisengageConfirm = true;
    }

    handleDisengageClick(event) {
        let selectedDriverData = this.data.find(record => record.Id === this.selectedDriverId);
        selectedDriverData.SC_Status__c = 'Disengaged';
        this.callUpdateAccountClient(selectedDriverData);
        this.data = this.data.filter(contractor => {
            return (!contractor.SC_Status__c.toLowerCase().includes('disengaged'));
        });
        this.openDisengageConfirm = false;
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
        
        this.fileErrorMessage = '';
        this.showFrontBackRadioBtn = false;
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
        this.showFrontBackRadioBtn = true;
        this.fileErrorMessage = '';
    }
    

    onChangeRTWDetails(event){
        const fieldName = event.target.name;
        const fieldValue = event.target.value.trim();
        const contractorIndex = this.selectedContractor.currentClickIndex;

        if (fieldName == 'expiryDate') {
            const selectedDate = new Date(event.target.value);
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

    onChangeLicenseDetails(event) {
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
    

    


    async saveRTWandDLdata(){
        
        let allFieldsValid = true;
        const childComp = this.template.querySelector('c-image-capture');
        let inputFields;
        
        if(this.selectedOption == 'RTW'){
            inputFields = this.template.querySelectorAll('.expiryDate-edit');
        }else{
            inputFields = this.template.querySelectorAll('.licenseNumber,.licenseExpiryDate,.typeOfLicense');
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
        }
        else{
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
                if (this.checkDLandRTWExpiry(this.data[this.selectedContractor.currentClickIndex].RTW_Expiry_Date__c) == 'expiring') {
                    this.data[this.selectedContractor.currentClickIndex].isRTWExpired = false;
                    this.data[this.selectedContractor.currentClickIndex].isRTWExpiring = true;
                    this.data[this.selectedContractor.currentClickIndex].rtwLicenseNotVerify = false;
                }else{
                    this.data[this.selectedContractor.currentClickIndex].isRTWExpired = false;
                    this.data[this.selectedContractor.currentClickIndex].isRTWExpiring = false;
                    this.data[this.selectedContractor.currentClickIndex].rtwLicenseNotVerify = true;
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
                if (this.checkDLandRTWExpiry(this.data[this.selectedContractor.currentClickIndex].Driving_Licence_Expiry_Date__c) == 'expiring') {
                    this.data[this.selectedContractor.currentClickIndex].isDLExpired = false;
                    this.data[this.selectedContractor.currentClickIndex].isDLExpiring = true;
                    this.data[this.selectedContractor.currentClickIndex].drivingLicenseNotVerify = false;
                }else{
                    this.data[this.selectedContractor.currentClickIndex].isDLExpired = false;
                    this.data[this.selectedContractor.currentClickIndex].isDLExpiring = false;
                    this.data[this.selectedContractor.currentClickIndex].drivingLicenseNotVerify = true;
                }
            }
            
            await this.callUpdateAccountClient(this.data[this.selectedContractor.currentClickIndex]);
        }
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
                console.log('this.selectedContractorId@@',this.selectedContractorId);
                
                saveUplodededFiles({ parentId: this.selectedContractorId, fileName: fileDocName, base64Data: file.base64Data, contentType: file.fileType, docType: docType });
                
                this.dispatchEvent(new ShowToastEvent({ title: 'Success', message: 'Files Uploaded Successfully', variant: 'success' }));

            }
        }catch (error) {
            console.error('Error in handleUpload:',error);
        }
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

    rtwDataAdded(event){
        const addRTWExpiryDate = event.detail.rtwExpiryDate;
         if( addRTWExpiryDate != null){
            if (this.checkDLandRTWExpiry(addRTWExpiryDate) == 'expiring' || addRTWExpiryDate != undefined  || addRTWExpiryDate != '') {
                this.data[this.currentIndex].rtwDataNotAvaliable = false;
                this.data[this.currentIndex].isRTWExpiring = true;
                this.data[this.currentIndex].rtwLicenseNotVerify = false;
            }else{
                this.data[this.currentIndex].rtwDataNotAvaliable = false;
                this.data[this.currentIndex].isRTWExpiring = false;
                this.data[this.currentIndex].rtwLicenseNotVerify = true;
            }
        }else{
            this.data[this.currentIndex].rtwDataNotAvaliable = false;
            this.data[this.currentIndex].isRTWExpiring = false;
            this.data[this.currentIndex].rtwLicenseNotVerify = true;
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
            }
        }else{
            this.data[this.currentIndex].licenseDataNotAvaliable = false;
            this.data[this.currentIndex].isDLExpiring = false;
            this.data[this.currentIndex].drivingLicenseNotVerify = true;
        }
        this.FetchMCandSCDetails();
        this.dlNoDataSectionModal = false;
        this.dispatchEvent(new ShowToastEvent({ title: 'Success', message: 'Data Added Successfully', variant: 'success' }));

    }

    disconnectedCallback() {
        document.removeEventListener('click', this.handleOutsideClick.bind(this));
    }



}