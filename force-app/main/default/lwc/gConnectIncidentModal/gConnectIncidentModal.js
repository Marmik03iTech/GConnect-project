import { LightningElement, api, track, wire } from 'lwc';
import createIncident from '@salesforce/apex/IncidentController.createIncident';

import getMultiplePicklistValues from '@salesforce/apex/ConnectAppController.getMultiplePicklistValues';
import saveUplodededFiles from '@salesforce/apex/ImageUploaderController.saveUplodededFiles';
import uploadChunkedFile from '@salesforce/apex/ImageUploaderController.uploadChunkedFile';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import SF_URL from '@salesforce/label/c.SF_URL';


export default class GConnectIncidentModal extends LightningElement {

    @api recordId;
    @track isIncidentInputDetailsModal = true;
    @track isConfirmationModalOpen = false;
    @track isSuccessOpenModal = false;
    @track incidentDetails = {};
    @track dateOfIncident = new Date().toISOString().split('T')[0];
    @api uploadSectionName;

    SF_URL = SF_URL;
    @track evidenceUploadIcon = `${HEADER_ICONS}/HeaderIcons/EvidenceUpload.png`;
    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
    @track successArrow = `${HEADER_ICONS}/HeaderIcons/SuccessArrow.png`;
    @track pdfIcon = `${HEADER_ICONS}/HeaderIcons/PDF.png`;
    @track uploadedFiles = [];
    @track isImage = false;
    @track errorMessage = '';
    @track incidentId;
    @track incidentname;
    @track type_option = [];
		@track contentVersionId;


    @track isFileModuleError = false;
    @track fileModuleError = null;


    handleInputChange(event) {
        const fieldName = event.target.name;
        const fieldValue = event.target.value.trim();

        if (fieldName === 'dateOfIncident') {

            const selectedDate = new Date(fieldValue);
            const today = new Date();+
            today.setHours(0, 0, 0, 0);
            selectedDate.setHours(0, 0, 0, 0);
            if (selectedDate > today) { 
                event.target.setCustomValidity('Future dates are not allowed.');
            }else if(selectedDate === ''){
                event.target.setCustomValidity('This field cannot be empty.');
            } 
            else {
                event.target.setCustomValidity('');
            }
            event.target.reportValidity();
            this.dateOfIncident = fieldValue;
            this.incidentDetails.dateOfIncident = fieldValue;
        }
        if(fieldName == 'title'){
            if (fieldValue === '') {
                event.target.setCustomValidity('This field cannot be empty.');
            } else {
                event.target.setCustomValidity('');
            }
            event.target.reportValidity();
        }

        this.incidentDetails = { ...this.incidentDetails, [fieldName]: fieldValue };
    }




    closeModal(event) {

        const closeEvent = new CustomEvent('callclosemethod', {
            detail: 'close'
        })
        this.dispatchEvent(closeEvent);

    }

    closeSuccessModal() {
        this.isSuccessOpenModal = false;
        const closeSuccessEvent = new CustomEvent('closesuccess', {
            detail: { message: 'Success modal closed' }
        });
        this.dispatchEvent(closeSuccessEvent);
    }

    handleContinueClick() {
        const allValid = [...this.template.querySelectorAll('lightning-input,lightning-combobox')]
            .reduce((validSoFar, inputField) => {
                inputField.reportValidity();
                return validSoFar && inputField.checkValidity();
            }, true);

        if (allValid) {
            const childComp = this.template.querySelector('c-g-connect-evidence-upload');

            if (childComp) {
                const fileData = childComp.getEvidenceFiles();
                if (fileData) {

                    if (fileData.evidenceFiles.length > 0) {
                        this.uploadedImages = fileData.evidenceFiles;
                        this.isFileModuleError = false;
                        this.isConfirmationModalOpen = true;
                        this.isIncidentInputDetailsModal = false;
                    }
                    else {
                        this.fileModuleError = 'Please! upload evidence files.';
                        this.isFileModuleError = true;
                        this.isConfirmationModalOpen = false;
                        this.isIncidentInputDetailsModal = true;
                        return;
                    }
                } else {
                    console.error('No data returned from child component');
                }
            }

        }
    }


    goBackbtn() {
        this.isConfirmationModalOpen = false;
        this.isIncidentInputDetailsModal = true;

        const style = document.createElement('style');
        style.innerText = `
                
                .inputbold lightning-input label {
                    font-weight: bold !important;
                    color: black !important;
                }
        `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 10);
    }

    @wire(getMultiplePicklistValues, { objectName: 'Incident__c', fieldNames: ['Type__c'] })
    wiredPicklistOptions({ error, data }) {
        if (data) {
            if (data.Type__c) {
                this.type_option = data.Type__c.map(value => {
                    return { label: value, value: value };
                });
            }

        } else if (error) {
            console.error('Error in getting Picklist Values:', error);
        }
    }

    connectedCallback() {
        this.incidentDetails.dateOfIncident = this.dateOfIncident;
        const style = document.createElement('style');
        style.innerText = `
                    
                    .inputbold lightning-input label {
                        font-weight: bold !important;
                        color: black !important;
                    }     

            `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);

    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(evt);
    }

    uploadFileInChunks(file, parentId) {
        return new Promise((resolve, reject) => {
            const CHUNK_SIZE = 750000;
            const uploadSessionId = `${file.name}_${Date.now()}`;
            let position = 0;
            const base64Data = file.base64Data;
            const totalLength = base64Data.length;
    
            const uploadNextChunk = () => {
                const end = Math.min(position + CHUNK_SIZE, totalLength);
                const chunk = base64Data.substring(position, end);
                const isLastChunk = end >= totalLength;
                console.log('chunk-->', chunk);
                console.log('isLastChunk-->', isLastChunk);
                uploadChunkedFile({
                    fileName: file.name,
                    base64Data: chunk,
                    contentType: file.fileType,
                    docType: file.docType,
                    parentId: parentId,
                    uploadSessionId: uploadSessionId,
                    isLastChunk: isLastChunk,
										contentVersionId : this.contentVersionId
                }).then((result) => {
										this.contentVersionId = result;
                    if (isLastChunk) {
                        resolve();
                    } else {
                        position = end;
                        uploadNextChunk();
                    }
                }).catch(error => {
                    console.error('Chunk Upload Error:', error);
                    reject(error);
                });
            };
    
            uploadNextChunk();
        });
    }


    async uploadFiles(incidentId) {
        if (this.uploadedImages.length > 0) {
            try {
                
                for (const file of this.uploadedImages) {
                    console.log('file.isImage-->',file.isImage);
                    if (file.isImage) {
                        saveUplodededFiles({ parentId: incidentId, fileName: file.name, base64Data: file.base64Data, contentType: file.fileType, docType: file.docType });
                    }else{
                        await this.uploadFileInChunks(file, incidentId);
                    }
                    
                }
                this.showToast('Success', 'Files Uploaded Successfully', 'success');
            } catch (error) {
                this.uploadedImages = [];
                console.error('Error in handleUpload:', error);
            }
        }
    }

    handleSubmit() {
        this.incidentDetails.accountId = this.recordId;


        createIncident({ incidentDetailsJson: JSON.stringify(this.incidentDetails) })
            .then(result => {
                this.showToast('Success', 'Incident created successfully!', 'success');
                this.incidentId = result.incidentId;
                this.incidentname = result.incidentname;
                this.uploadFiles(this.incidentId);

                const selectEvent = new CustomEvent('newincidentrecord', {
                    detail: this.incidentId
                });
                this.dispatchEvent(selectEvent);

                this.isConfirmationModalOpen = false;
                this.isSuccessOpenModal = true;
            })
            .catch(error => {
                this.showToast('Error while Cretaing an Incident', error.body.message, 'error');
                this.isSuccessOpenModal = false;
            });

        

    }

    showErrorToast(message) {
        this.dispatchEvent(new ShowToastEvent({ title: 'Error', message: message, variant: 'error' }));
    }

}