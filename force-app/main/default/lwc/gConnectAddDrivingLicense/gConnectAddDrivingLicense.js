import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';
import createRTWandDLData from '@salesforce/apex/AccountMainContractorController.createRTWandDLData';
import saveUplodededFiles from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';

export default class GConnectAddDrivingLicense extends LightningElement {

    @api recordId;
    @api accountName;
    @api fileModuleError = '';
    @api isFileModuleError = false;
    spinner = false;
    updateErrorMessage = '';
    isError = false;
    


    @track collectDetails = {};
    @track collectLicenseDetails = {};

    @track licenseTypes_option = [];
    @track licenseCategory_option = [];
    @track uploadFiles = [];
    @track frontDocFiles = [];
    @track backDocFiles = [];

    @track licenseFilesUploded = false;
    
    @track fileErrorMessage = false;
    @track isProfileUploadOpned = false;
    @track showImageCaptureModal = false;
    @track showFileUploadModal = false;
    @track showProfileUploadModal = false;

    @track expiryDate = null;
    @track showCboxCategoryError = false;

    @track showFrontBackRadioBtn = true; 

     // For Getting the PickList Values from the Account object for listed fields 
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

    connectedCallback(){
        
        const style = document.createElement('style');
        style.innerText = `
                .slds-modal__content{
                    color: var(--color-primary) !important;
                }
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

    onChangeLicenseDetails(event) {
        this.expiryDate = null;
        if(event.target.name == 'licenseExpiryDate'){
      
            // this.expiryDate = event.target.value.trim();

                const selectedDate = new Date(event.target.value);
                const minDate = new Date();
                minDate.setHours(0, 0, 0, 0);
                if (selectedDate < minDate) {
                    
                    event.target.setCustomValidity("Past date is not allowed.");
                } else {
                    event.target.setCustomValidity("");
                    this.collectLicenseDetails[event.target.name] = event.target.value.trim();
                    this.expiryDate = event.target.value.trim();
                    
                }
                event.target.reportValidity();
            
        }

        if (event.target.name == 'typeOfLicense') {
            if (event.target.value.trim() == 'International') {
                this.applyLicenseNumberValidation = false;
            } else {
                this.applyLicenseNumberValidation = true;
            }
            this.collectLicenseDetails['typeOfLicense'] = event.target.value.trim();
        }
        else if (event.target.type == 'checkbox') {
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
            if (!licenseNumberPattern.test(licenseNumber) && this.applyLicenseNumberValidation) {
                errorMessage = 'Licence number must be alphanumeric.';
            } else {
                errorMessage = '';
            }

            if ((licenseNumber.length < 16 || licenseNumber.length > 18) && this.applyLicenseNumberValidation) {
                errorMessage = 'Licence number must be between 16 and 18 characters.';
            } else {
                errorMessage = '';
            }

            if (errorMessage == '' || errorMessage == null || errorMessage == undefined) {
                this.collectLicenseDetails['licenseNumber'] = event.target.value.trim();
            }
            event.target.setCustomValidity(errorMessage);
            event.target.reportValidity();
        }
        else {
            this.collectLicenseDetails[event.target.name] = event.target.value.trim();
        }
    }

    clickFrontBackUpload(event) {
        this.isProfileUploadOpned = true;
        this.showImageCaptureModal = true;
        this.showFileUploadModal = true;
        this.showProfileUploadModal = false;
        this.isFileModuleError = false;
        this.fileModuleError = '';
        this.showFrontBackRadioBtn = true;
    }

    async callConfirmDrivingLicense() {
        const childComp = this.template.querySelector('c-image-capture');

        let allFieldsValid = true;
        const inputFields = this.template.querySelectorAll('.licenseNumber,.licenseExpiryDate,.typeOfLicense');
        inputFields.forEach(inputField => {
            let value = inputField.value;
            if (!inputField.classList.contains('typeOfLicense')) {
                value = value.trim();
            }
            inputField.value = value;
            inputField.reportValidity();
            if (!inputField.checkValidity()) {
                allFieldsValid = false;
                inputField.focus();
            }

        });
        // const checkboxes = this.template.querySelectorAll('.licenseCategory');
        // let isAnyChecked = Array.from(checkboxes).some(cb => cb.checked);
        // this.showCboxCategoryError = !isAnyChecked;
        // if (!isAnyChecked) {
        //     allFieldsValid = false;
        // }

        if (this.frontDocFiles.length == 0 || (this.showFrontBackRadioBtn && this.backDocFiles.length == 0)) {
            this.fileErrorMessage = true;
        } else {
            this.fileErrorMessage = false;

        }

        if (allFieldsValid && !this.fileErrorMessage ) {
            this.spinner = true
            this.collectDetails['confirmDrivingLicenseDetails'] = this.collectLicenseDetails;

            if (this.fileErrorMessage == false) {
                await this.uploadAllFiles();
                if (childComp) {
                    childComp.resetFiles();
                }
            }

            if (this.licenseFilesUploded == true) {
                await this.updateConfirmDetails();
                this.spinner = false;
            }

        }

    }

    updateConfirmDetails() {
        this.spinner = true;
        
        let collectLicenseDetails = this.collectDetails['confirmDrivingLicenseDetails'];
        
        createRTWandDLData({ jsonData: JSON.stringify(collectLicenseDetails), recordId : this.recordId, section : 'DL'})
        .then((response) => {
            
            if(response == 'success'){
                this.isError = false;
                this.spinner = false;

                const eventDataSaveModal = new CustomEvent('calldldatasavemethod', {
                    detail: {
                        dlExpiryDate: this.expiryDate
                    }
                });
                
                this.dispatchEvent(eventDataSaveModal);
                //this.showToast('Success', 'Driving License data Added succesfully', 'success');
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
        const childComp = this.template.querySelector('c-image-capture');

        if (childComp) {
            
            const data = childComp.getUploadDocs();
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
                let fileDocName = this.accountName + '_' + 'DL' + ' ' + file.docType;
                
                let docType = null;
                if (file.docType == 'Front') {
                    docType = 'Right To Work Front';
                } else {
                    docType = 'Right To Work Back';
                }
                
                saveUplodededFiles({ parentId: this.recordId, fileName: fileDocName, base64Data: file.base64Data, contentType: file.fileType, docType: docType });
                this.licenseFilesUploded = true;
                this.showToast('Success', 'Files Uploaded Successfully', 'success');
            }

        } catch (error) {
            this.licenseFilesUploded = false;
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