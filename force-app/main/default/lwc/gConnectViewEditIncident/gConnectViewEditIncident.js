import { LightningElement, api , track, wire } from 'lwc';
import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getEvidenceViaIncidentId from '@salesforce/apex/IncidentController.getEvidenceViaIncidentId';
import updateIncidents from '@salesforce/apex/IncidentController.updateIncidents';

export default class GConnectViewEditIncident extends LightningElement {

    @api incidentId;
    @api incidentData;
    @api viewModeEnabled;
    @api editModeEnabled;

    @track evidenceList = [];

    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;
    @track pdfIcon = `${HEADER_ICONS}/HeaderIcons/PDF.png`;

    @wire(getEvidenceViaIncidentId, { incidentId: '$incidentId', docType: 'Incident' })
    wiredEvidence({ error, data }) {
        if (data) {
            this.evidenceList = data;
            console.log('this.evidenceList-->',this.evidenceList);
        } else if (error) {
            console.error('Error in getting Evidence Images:', error);
        }
    }

    constructor(){
        super();
    }

    connectedCallback(){
        console.log('this.incidentId-->',this.incidentId);
        console.log('this.incidentData-->',this.incidentData);
        console.log('this.viewModeEnabled-->',this.viewModeEnabled);
        console.log('this.editModeEnabled-->',this.editModeEnabled);

        const style = document.createElement('style');
        style.innerText = `
                .inputbold lightning-input label {
                    font-weight: bold !important;
                    color: black !important;
                }   
                .inputbold lightning-textarea label {
                    font-weight: bold !important;
                    color: black !important;
                }
            `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);
        
    }

    closeIncidentModal(){
        this.viewModeEnabled = false;
        this.editModeEnabled = false;
        const eventCloseModal = new CustomEvent('callclosemethod');
        this.dispatchEvent(eventCloseModal);
    }

    handleEditIncident(event){
        this.viewModeEnabled = false;
        this.editModeEnabled = true;
    }

    handleInputChange(event) {
        const field = event.target.dataset.field;
        if(field == 'Date_of_Incident__c'){
            const selectedDate = new Date(event.target.value); 
            const today = new Date(); 
            today.setHours(0, 0, 0, 0);
            selectedDate.setHours(0, 0, 0, 0);
            if (selectedDate > today) {
                event.target.setCustomValidity('Future dates are not allowed.');
            } else {
                event.target.setCustomValidity(''); 
            }
            event.target.reportValidity();
        }
        
        this.incidentData = { ...this.incidentData, [field]: event.target.value };
        
    }

    handleSaveIncident() {
        const allValid = [...this.template.querySelectorAll('lightning-input')]
        .reduce((validSoFar, inputField) => {
            inputField.reportValidity(); 
            return validSoFar && inputField.checkValidity();  
        }, true);

        if (!allValid) {
            return; 
        }
        console.log('this.incidentData-Update->', this.incidentData);
        
        updateIncidents({ incidentIds: [this.incidentId], incidentUpdateData: this.incidentData })
            .then(result => {
                console.log('result-->', result);
                if (result === 'SUCCESS') {
                    this.showToast('Success', 'Incident updated successfully', 'success');
                    this.closeIncidentModal();
                }
                else {
                    this.showToast('Error', 'Error while updating the Incident: ' + result, 'error');
                }

            })
            .catch(error => {
                this.showToast('Error', 'Error updating incident: ' + error, 'error');
            });
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }

}