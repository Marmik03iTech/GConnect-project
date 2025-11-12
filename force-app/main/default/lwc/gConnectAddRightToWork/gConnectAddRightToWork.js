import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';
import createRTWandDLData from '@salesforce/apex/AccountMainContractorController.createRTWandDLData';
import saveUplodededFiles from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';

export default class GConnectAddRightToWork extends LightningElement {

    @api recordId;
    @api accountName;
    @api fileModuleError = '';
    @api isFileModuleError = false;
    spinner = false;
    updateErrorMessage = '';
    isError = false;
    

    @track selectedRTWOption;

    @track collectDetails = {};
    @track collectForm64Details = {};

    @track cIStatus_option = [];
    @track rtw_option = [];
    @track filtered_rtw_option = [];
    @track settledStatus_option = [];
    @track bioEvi_option = [];
    @track uploadFiles = [];
    @track frontDocFiles = [];
    @track backDocFiles = [];

    @track showAccessCode = false;
    @track showFileUploadCombo = false;
    @track isRTWDoc = false;
    @track citizenshipIsEEU = false;
    @track showRTWExpiryDate = false;
    @track showBioEviError = false;
    @track rtwFilesUploded = false;
    
    @track fileErrorMessage = false;
    @track isProfileUploadOpned = false;
    @track showImageCaptureModal = false;
    @track showFileUploadModal = false;
    @track showProfileUploadModal = false;

    @track expiryDate = null;

    @track showFrontBackRadioBtn = false; //--271025

    @track allowedRTWOptions = {
        'British passport/UK National': [
            { "label": "British passport", "value": "British passport" },
            { "label": "British Birth or Adoption Certificate", "value": "British Birth or Adoption Certificate" },
            { "label": "Naturalisation", "value": "Naturalisation" }
        ],
        'Rest Of The World': [
            { "label": "Work Visa", "value": "Work Visa" },
            { "label": "Work Permit", "value": "Work Permit" },
            { "label": "Other", "value": "Other" }
        ],
    };

     // For Getting the PickList Values from the Account object for listed fields 
     @wire(getMultiplePicklistValues, { objectName: 'Account', fieldNames: ['Biometric_Evidence__c', 'Right_to_work_document__c', 'Settled_Status__c', 'Citizenship_Immigration_status__c'] })
     wiredPicklistOptions({ error, data }) {
         if (data) {
             if (data.Citizenship_Immigration_status__c) {
                 this.cIStatus_option = data.Citizenship_Immigration_status__c.map(value => {
                     return { label: value, value: value };
                 });
             }
             if (data.Settled_Status__c) {
                 this.settledStatus_option = data.Settled_Status__c.map(value => {
                     return { label: value, value: value };
                 });
             }
             if (data.Right_to_work_document__c) {
                 this.rtw_option = data.Right_to_work_document__c.map(value => {
                     return { label: value, value: value };
                 });
             }
             if (data.Biometric_Evidence__c) {
                 this.bioEvi_option = data.Biometric_Evidence__c.map(value => {
                     return { label: value, value: value };
                 });
             }
            
         } else if (error) {
             console.error('Error in getting Picklist Values:', error);
         }
     }

    connectedCallback(){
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

                .add-rtw-modal .slds-modal__container{
                    max-width: 100% !important; 
                    width: 60% !important;
                } 

                .file_upload.slds-modal__container {
                    max-width: 100% !important; 
                    width: 50% !important;
                    box-shadow: 0 4px 10px rgba(0, 0, 0, 0.3)  !important;
                }

                .biometricEvidence  .slds-form-element__control{
                    display: inline-flex !important;
                }

                .fileBtn .slds-button{
                    border: 1px solid var(--color-Active-button-bg) !important;
                    background-color: var(--color-Active-button-bg) !important;
                    color:var(--color-Active-button-font) !important;
                }

                .fileBtn .slds-button:hover{
                    transform: none !important;
                }

        `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 10);
        
    }

    onChangeForm64Details(event) {
        if (event.target.name === 'citi_Immi_status') {
            if (event.target.value == 'EU/EEA/Swiss Citizen') {
                this.citizenshipIsEEU = true;
                this.isRTWDoc = false;
                this.showFileUploadCombo = false;
                this.showAccessCode = false;
                this.showRTWExpiryDate = false;

            } else {
                this.citizenshipIsEEU = false;
                this.isRTWDoc = true;
                this.showFileUploadCombo = false;
                this.showAccessCode = false;
                let citiImmiStatus = event.target.value;
                this.rtw_option = this.allowedRTWOptions[citiImmiStatus];
            }
        }
        if (event.target.name === 'rtwDoc') {
            if (event.target.value == 'British passport') {
                this.selectedRTWOption = 'Passport';
                this.showRTWExpiryDate = true;
            } else if (event.target.value == 'British Birth or Adoption Certificate') {
                this.selectedRTWOption = 'Adoption';
                this.showRTWExpiryDate = false;
            } else if (event.target.value == 'Naturalisation') {
                this.selectedRTWOption = 'Naturalisation';
                this.showRTWExpiryDate = false;
            } else if (event.target.value == 'Work Visa') {
                this.selectedRTWOption = 'Visa';
                this.showRTWExpiryDate = true;
            } else if (event.target.value == 'Work Permit') {
                this.selectedRTWOption = 'Permit';
                this.showRTWExpiryDate = true;
            } else if (event.target.value == 'Other') {
                this.selectedRTWOption = 'Other';
                this.showRTWExpiryDate = true;
            }
            this.showFileUploadCombo = true;
        }
        if (event.target.name === 'biometricEvidence') {
            if (event.target.value == 'Yes') {
                this.showFileUploadCombo = true;
                this.showAccessCode = false;
                this.selectedRTWOption = 'Biometric';
            }
            else {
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
            if (accessCodeValue.length == 9) {
                let plainDigitsPattern = /^\d{9}$/;
                let plainAlphabetsPattern = /^[A-Z]{9}$/;

                if (plainDigitsPattern.test(accessCodeValue) || plainAlphabetsPattern.test(accessCodeValue)) {
                    errorMessage = 'Access code must be alphanumeric.';
                }
            }
            event.target.setCustomValidity(errorMessage);
            event.target.reportValidity();
        }
        if (event.target.type == 'date') {
            if (event.target.name == 'dateOfEntry') {
                const selectedDate = new Date(event.target.value);
                const minDate = new Date();
                if (selectedDate > minDate) {
                    event.target.setCustomValidity("Not allowing future date.");
                } else {
                    event.target.setCustomValidity("");
                    this.collectForm64Details[event.target.name] = event.target.value.trim();
                }
                event.target.reportValidity();
            }
            this.expiryDate = null;
            if (event.target.name == 'expiryDate') {

                const selectedDate = new Date(event.target.value);
                const minDate = new Date();
                minDate.setHours(0, 0, 0, 0);
                if (selectedDate < minDate) {
                    
                    event.target.setCustomValidity("Past date is not allowed.");
                } else {
                    event.target.setCustomValidity("");
                    this.collectForm64Details[event.target.name] = event.target.value.trim();
                    this.expiryDate = event.target.value.trim();
                    
                }
                event.target.reportValidity();
            }
        }
        this.collectForm64Details[event.target.name] = event.target.value.trim();
    }

    clickFrontBackUpload(event) {
        this.isProfileUploadOpned = true;
        this.showImageCaptureModal = true;
        this.showFileUploadModal = true;
        this.showProfileUploadModal = false;
        this.isFileModuleError = false;
        this.fileModuleError = '';
        this.showFrontBackRadioBtn = false;//--271025
    }

    async callConfirmForm64() {
        let allFieldsValid = true;

        const childComp = this.template.querySelector('c-image-capture');
        const inputFields = this.template.querySelectorAll('.dateOfEntry,.accessCode,.settledStatus,.rtwDoc,.citi_Immi_status,.expiryDate');
        inputFields.forEach(inputField => {
            let value = inputField.value;
            if (!inputField.classList.contains('citi_Immi_status') && !inputField.classList.contains('rtwDoc') && !inputField.classList.contains('settledStatus')) {
                value = value.trim();
            }
            inputField.value = value;
            inputField.reportValidity();
            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus();
                return;
            }

        });

        // Validate radio group
        let radioGrpValue;
        if (this.citizenshipIsEEU) {
            const radioGroup = this.template.querySelector('.biometricEvidence');
            radioGrpValue = radioGroup.value;
            if (radioGroup.value === '' || radioGroup.value === undefined) {
                this.showBioEviError = true;
                return;
            }
            else {
                this.showBioEviError = false;
            }
        } else {
            this.showBioEviError = false;
        }

        if(this.frontDocFiles.length == 0 || (this.showFrontBackRadioBtn && this.backDocFiles.length == 0)) {
            this.fileErrorMessage = true;
        } else {
            this.fileErrorMessage = false;
        }

        let confirmSuccess = false;
        if (allFieldsValid && !this.showBioEviError) {
            if (this.citizenshipIsEEU) {
                if ((radioGrpValue === 'Yes' && !this.fileErrorMessage) || radioGrpValue === 'No') {
                    confirmSuccess = true;
                }
                else{
                    confirmSuccess = false;
                    return;
                }
            } else {
                if (!this.fileErrorMessage) {
                    confirmSuccess = true;
                }
                else{
                    confirmSuccess = false;
                    return;
                }
            }
            
        }
        if (confirmSuccess == true) {
            this.spinner = true;
            this.collectDetails['confirmRightToWorkDetails'] = this.collectForm64Details;
            if (this.fileErrorMessage == false) {
                await this.uploadAllFiles();
                if (childComp) {
                    childComp.resetFiles();
                }
            }
            console.log('this.rtwFilesUploded',this.rtwFilesUploded);
            console.log('radioGrpValue',radioGrpValue);
            
            if (this.rtwFilesUploded == true || radioGrpValue == 'No') {
                await this.updateConfirmDetails();
                this.spinner = false;
            }
        }

    }

    updateConfirmDetails() {
        console.log('updateConfirmDetails method');
        
        this.spinner = true;
        let confirmRightToWorkDetails = this.collectDetails['confirmRightToWorkDetails'];
        console.log('this.recordId add right to work' ,this.recordId);
        
        createRTWandDLData({ jsonData: JSON.stringify(confirmRightToWorkDetails), recordId : this.recordId, section : 'RTW'})
        .then((response) => {
            if(response == 'success'){
                this.isError = false;
                this.spinner = false;
                
                
                const eventDataSaveModal = new CustomEvent('callrtwdatasavemethod', {
                    detail: {
                        rtwExpiryDate: this.expiryDate
                    }
                });
                this.dispatchEvent(eventDataSaveModal);
                //this.showToast('Success', 'Right To Work data Added succesfully', 'success');
                
            }else{
                this.isError = true;
                this.updateErrorMessage = response;
            }
        })
        .catch((error) => {
            this.spinner = false;
            this.updateErrorMessage = error;
            this.isError = true;
        });
        //this.closeModal();    
    }

    handleSaveFiles(event) {
        // Getting List From Child Comp.
        console.log('data@@');
        const childComp = this.template.querySelector('c-image-capture');

        if (childComp) {
            
            const data = childComp.getUploadDocs();
            console.log('data@@',data);
            
            if (data) {
                
                if (data.uploadFrontFiles.length > 0 || data.capturedFrontFiles.length > 0) {
                    this.frontDocFiles = data.uploadFrontFiles.length > 0 ? data.uploadFrontFiles : data.capturedFrontFiles;
                } else {
                    this.fileModuleError = 'Please Upload the related Front File';
                    this.isFileModuleError = true;
                    return;
                }
                if(this.showFrontBackRadioBtn){
                    if (data.uploadBackFiles.length > 0 || data.capturedBackFiles.length > 0) {
                        this.backDocFiles = data.uploadBackFiles.length > 0 ? data.uploadBackFiles : data.capturedBackFiles;
                    } else {
                        this.fileModuleError = 'Please Upload the related Back File';
                        this.isFileModuleError = true;
                        return;
                    }
                }
            } else {
                console.log('No data returned from child component');
            }
            
        } else {
            console.log('Child component not found');
        }

        this.isProfileUploadOpned = false;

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
                let fileDocName = this.accountName + '_' + 'RTW' + ' ' + file.docType;
                
                let docType = null;
                if (file.docType == 'Front') {
                    docType = 'Right To Work Front';
                } else {
                    docType = 'Right To Work Back';
                }
                
                saveUplodededFiles({ parentId: this.recordId, fileName: fileDocName, base64Data: file.base64Data, contentType: file.fileType, docType: docType });
                this.rtwFilesUploded = true;
                this.showToast('Success', 'Files Uploaded Successfully', 'success');
            }

        } catch (error) {
            this.rtwFilesUploded = false;
            console.error('Error in handleUpload:', error);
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

    closeModal() {
        const eventCloseModal = new CustomEvent('callclosemethod');
        this.dispatchEvent(eventCloseModal);
    }

    handleFileCancel(event) {
        this.isProfileUploadOpned = false;
    }

}